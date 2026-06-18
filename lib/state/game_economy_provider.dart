// File name: lib/state/game_economy_provider.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/game_models.dart';

final selectedGeneratorIdProvider = StateProvider<String?>((ref) => null);

class GameEvent {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const GameEvent({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class OfflineReport {
  final int minutesAway;
  final double earnedIqd;
  final double fuelBurned;

  const OfflineReport({
    required this.minutesAway,
    required this.earnedIqd,
    required this.fuelBurned,
  });
}

class GameStateContainer {
  final PlayerProfile profile;
  final Map<String, List<GeneratorState>> districtGenerators;

  List<GeneratorState> get generators => districtGenerators[profile.currentDistrict] ?? [];

  final double currentMarketFuelPrice;
  final int priceTrend;
  final List<double> priceHistory;
  final String activeCampaignName;
  final int campaignTimeRemaining;
  final double customerAttractionChance;
  final GameEvent? activeEventDialog;
  final bool isHeatwaveActive;
  final int heatwaveTimeRemaining;
  final OfflineReport? offlineReport;

  final int inGameHour;
  final int inGameMinute;
  final bool hasActiveWasta;
  final int prestigeLevel;

  GameStateContainer({
    required this.profile,
    required this.districtGenerators,
    required this.currentMarketFuelPrice,
    required this.priceTrend,
    required this.priceHistory,
    required this.activeCampaignName,
    required this.campaignTimeRemaining,
    required this.customerAttractionChance,
    required this.activeEventDialog,
    required this.isHeatwaveActive,
    required this.heatwaveTimeRemaining,
    required this.offlineReport,
    required this.inGameHour,
    required this.inGameMinute,
    required this.hasActiveWasta,
    required this.prestigeLevel,
  });

  GameStateContainer copyWith({
    PlayerProfile? profile,
    Map<String, List<GeneratorState>>? districtGenerators,
    double? currentMarketFuelPrice,
    int? priceTrend,
    List<double>? priceHistory,
    String? activeCampaignName,
    int? campaignTimeRemaining,
    double? customerAttractionChance,
    GameEvent? activeEventDialog,
    bool? isHeatwaveActive,
    int? heatwaveTimeRemaining,
    OfflineReport? offlineReport,
    bool clearOfflineReport = false,
    int? inGameHour,
    int? inGameMinute,
    bool? hasActiveWasta,
    int? prestigeLevel,
  }) {
    return GameStateContainer(
      profile: profile ?? this.profile,
      districtGenerators: districtGenerators ?? this.districtGenerators,
      currentMarketFuelPrice: currentMarketFuelPrice ?? this.currentMarketFuelPrice,
      priceTrend: priceTrend ?? this.priceTrend,
      priceHistory: priceHistory ?? this.priceHistory,
      activeCampaignName: activeCampaignName ?? this.activeCampaignName,
      campaignTimeRemaining: campaignTimeRemaining ?? this.campaignTimeRemaining,
      customerAttractionChance: customerAttractionChance ?? this.customerAttractionChance,
      activeEventDialog: activeEventDialog != null ? (activeEventDialog.title.isEmpty ? null : activeEventDialog) : this.activeEventDialog,
      isHeatwaveActive: isHeatwaveActive ?? this.isHeatwaveActive,
      heatwaveTimeRemaining: heatwaveTimeRemaining ?? this.heatwaveTimeRemaining,
      offlineReport: clearOfflineReport ? null : (offlineReport ?? this.offlineReport),
      inGameHour: inGameHour ?? this.inGameHour,
      inGameMinute: inGameMinute ?? this.inGameMinute,
      hasActiveWasta: hasActiveWasta ?? this.hasActiveWasta,
      prestigeLevel: prestigeLevel ?? this.prestigeLevel,
    );
  }
}

class GameEconomyNotifier extends StateNotifier<GameStateContainer> {
  Timer? _gameLoopTimer;
  Timer? _autoSaveTimer;
  final Random _random = Random();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const double baseFuelPrice = 500.0;
  static const double ampsPerCustomer = 5.0;
  static const double iqdPerAmpPerTick = 2.0;

  int _tickCounter = 0;

  GameEconomyNotifier() : super(_initialState()) {
    _loadFromFirebase();
    _startGameLoop();
    _startAutoSaveLoop();
  }

  static GameStateContainer _initialState() {
    return GameStateContainer(
      profile: const PlayerProfile(
        uid: "local_dev_user",
        level: 1,
        balanceIqd: 200000.0,
        goldenDinar: 10,
        fuelReservesLiters: 800.0,
        maxFuelCapacity: 5000.0,
        totalCustomers: 8,
        reputationStars: 4.5,
        hasTechnician: false,
        hasFuelDriver: false,
        unlockedDistricts: ['bayaa'],
        currentDistrict: 'bayaa',
      ),
      districtGenerators: {
        'bayaa': [
          const GeneratorState(
            id: "gen_001",
            modelName: "Scrap Tiger (Used)",
            capacityAmps: 50,
            fuelConsumptionPerHour: 12.0,
            currentHealth: 0.95,
            gridX: 100.0,
            gridY: 200.0,
            isRunning: true,
          )
        ]
      },
      currentMarketFuelPrice: baseFuelPrice,
      priceTrend: 0,
      priceHistory: List.filled(20, baseFuelPrice),
      activeCampaignName: "None",
      campaignTimeRemaining: 0,
      customerAttractionChance: 0.0,
      activeEventDialog: null,
      isHeatwaveActive: false,
      heatwaveTimeRemaining: 0,
      offlineReport: null,
      inGameHour: 8,
      inGameMinute: 0,
      hasActiveWasta: false,
      prestigeLevel: 0,
    );
  }

  Future<void> _loadFromFirebase() async {
    try {
      final docId = state.profile.uid;
      final doc = await _db.collection('users').doc(docId).get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final loadedProfile = PlayerProfile.fromMap(data['profile']);

        Map<String, List<GeneratorState>> loadedDistrictGenerators = {};
        if (data.containsKey('districtGenerators')) {
          final Map<String, dynamic> dgMap = data['districtGenerators'];
          dgMap.forEach((key, value) {
            loadedDistrictGenerators[key] = (value as List).map((g) => GeneratorState.fromMap(g)).toList();
          });
        } else {
          final List<dynamic> genList = data['generators'] ?? [];
          loadedDistrictGenerators['bayaa'] = genList.map((g) => GeneratorState.fromMap(g)).toList();
        }

        int lastSavedEpoch = data['lastSavedEpoch'] ?? DateTime.now().millisecondsSinceEpoch;
        int secondsAway = (DateTime.now().millisecondsSinceEpoch - lastSavedEpoch) ~/ 1000;

        OfflineReport? report;
        double addedOfflineIqd = 0.0;
        double burnedOfflineFuel = 0.0;

        double efficiencyMultiplier = 1.0 - (loadedProfile.globalFuelEfficiencyLevel * 0.05);

        if (secondsAway > 60) {
          int simulatedSeconds = min(secondsAway, 14400);

          double gridBurnPerSecond = 0.0;
          double gridProductionAmps = 0.0;

          for (var gens in loadedDistrictGenerators.values) {
            for (var gen in gens) {
              if (gen.isRunning && gen.currentHealth > 0.0) {
                gridBurnPerSecond += ((gen.fuelConsumptionPerHour * efficiencyMultiplier) / 3600.0);
                gridProductionAmps += gen.capacityAmps;
              }
            }
          }

          double demandedAmps = loadedProfile.totalCustomers * ampsPerCustomer;
          double totalFuelNeeded = gridBurnPerSecond * simulatedSeconds;
          double actualSecondsRan = totalFuelNeeded > loadedProfile.fuelReservesLiters
              ? (gridBurnPerSecond > 0 ? loadedProfile.fuelReservesLiters / gridBurnPerSecond : 0)
              : simulatedSeconds.toDouble();

          burnedOfflineFuel = gridBurnPerSecond * actualSecondsRan;

          if (gridProductionAmps > 0) {
            double effectiveAmps = min(gridProductionAmps, demandedAmps);
            addedOfflineIqd = effectiveAmps * iqdPerAmpPerTick * actualSecondsRan;
          }

          report = OfflineReport(
            minutesAway: secondsAway ~/ 60,
            earnedIqd: addedOfflineIqd,
            fuelBurned: burnedOfflineFuel,
          );
        }

        final finalProfile = loadedProfile.copyWith(
          balanceIqd: loadedProfile.balanceIqd + addedOfflineIqd,
          fuelReservesLiters: max(0, loadedProfile.fuelReservesLiters - burnedOfflineFuel),
        );

        state = state.copyWith(
          profile: finalProfile,
          districtGenerators: loadedDistrictGenerators,
          offlineReport: report,
          inGameHour: data['inGameHour'] ?? 8,
          inGameMinute: data['inGameMinute'] ?? 0,
          hasActiveWasta: data['hasActiveWasta'] ?? false,
          prestigeLevel: data['prestigeLevel'] ?? 0,
        );

      } else {
        _syncToFirebase();
      }
    } catch (e) {
      print("Error loading from Firebase: $e");
    }
  }

  void _syncToFirebase() {
    try {
      final docId = state.profile.uid;

      final serializedDistricts = state.districtGenerators.map(
              (key, value) => MapEntry(key, value.map((g) => g.toMap()).toList())
      );

      final payload = {
        'profile': state.profile.toMap(),
        'districtGenerators': serializedDistricts,
        'lastSavedEpoch': DateTime.now().millisecondsSinceEpoch,
        'inGameHour': state.inGameHour,
        'inGameMinute': state.inGameMinute,
        'hasActiveWasta': state.hasActiveWasta,
        'prestigeLevel': state.prestigeLevel,
      };
      _db.collection('users').doc(docId).set(payload, SetOptions(merge: true));
    } catch (e) {
      print("Failed to sync to Firebase: $e");
    }
  }

  void _startAutoSaveLoop() {
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _syncToFirebase();
    });
  }

  void _startGameLoop() {
    _gameLoopTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _processEconomyTick();
    });
  }

  int getCustomersNeededForNextLevel(int currentLevel) {
    return (currentLevel + 1) * 15;
  }

  void updateGeneratorPosition(String id, double x, double y) {
    String currentDist = state.profile.currentDistrict;
    List<GeneratorState> currentGens = state.districtGenerators[currentDist] ?? [];

    var updatedGens = currentGens.map((gen) {
      if (gen.id == id) return gen.copyWith(gridX: x, gridY: y);
      return gen;
    }).toList();

    var newMap = Map<String, List<GeneratorState>>.from(state.districtGenerators);
    newMap[currentDist] = updatedGens;

    state = state.copyWith(districtGenerators: newMap);
    _syncToFirebase();
  }

  void cutWastaCable() {
    if (state.hasActiveWasta) {
      state = state.copyWith(
        hasActiveWasta: false,
        profile: state.profile.copyWith(
          reputationStars: max(1.0, state.profile.reputationStars - 1.0),
        ),
      );
      _syncToFirebase();
    }
  }

  void prestigeReset() {
    if (state.profile.level >= 5) {
      final nextPrestige = state.prestigeLevel + 1;
      state = _initialState().copyWith(
        prestigeLevel: nextPrestige,
        profile: _initialState().profile.copyWith(
          balanceIqd: 300000.0,
          goldenDinar: 15,
        ),
      );
      _syncToFirebase();
    }
  }

  void _processEconomyTick() {
    _tickCounter++;

    int newMin = state.inGameMinute + 15;
    int newHour = state.inGameHour;
    if (newMin >= 60) {
      newMin = 0;
      newHour = (newHour + 1) % 24;
    }

    bool currentWasta = state.hasActiveWasta;
    if (!currentWasta && _tickCounter % 45 == 0 && _random.nextDouble() < 0.20) {
      currentWasta = true;
    }

    bool currentHeatwaveStatus = state.isHeatwaveActive;
    int currentHeatwaveTimer = state.heatwaveTimeRemaining;

    if (currentHeatwaveTimer > 0) {
      currentHeatwaveTimer--;
      if (currentHeatwaveTimer == 0) currentHeatwaveStatus = false;
    }

    double newFuelPrice = state.currentMarketFuelPrice;
    int currentTrend = state.priceTrend;
    List<double> updatedHistory = List.from(state.priceHistory);
    GameEvent? newEventDialog = state.activeEventDialog;
    var currentProfile = state.profile;

    if (_tickCounter % 20 == 0 && _random.nextDouble() < 0.25) {
      int eventType = _random.nextInt(4);
      switch (eventType) {
        case 0:
          newEventDialog = const GameEvent(title: "Baghdad Heatwave!", description: "Generators degrade 5x faster for 30s.", icon: Icons.thermostat, color: Colors.redAccent);
          currentHeatwaveStatus = true;
          currentHeatwaveTimer = 30;
          break;
        case 1:
          newEventDialog = const GameEvent(title: "Fuel Subsidy", description: "Prices crashed to 150 IQD!", icon: Icons.local_gas_station, color: Colors.greenAccent);
          newFuelPrice = 150.0;
          currentTrend = -1;
          break;
        case 2:
          newEventDialog = const GameEvent(title: "Cable Theft!", description: "Thieves stole lines. Lost 25,000 IQD.", icon: Icons.warning, color: Colors.orangeAccent);
          currentProfile = currentProfile.copyWith(balanceIqd: max(0, currentProfile.balanceIqd - 25000));
          break;
        case 3:
          newEventDialog = const GameEvent(title: "Viral Praise", description: "5 new houses hooked up to your grid!", icon: Icons.thumb_up, color: Colors.blueAccent);
          currentProfile = currentProfile.copyWith(totalCustomers: currentProfile.totalCustomers + 5);
          break;
      }
    }

    if (_tickCounter % 5 == 0 && newEventDialog == state.activeEventDialog) {
      double shift = (_random.nextDouble() * 100) - 50;
      newFuelPrice = (newFuelPrice + shift).clamp(200.0, 1200.0);
      currentTrend = shift >= 0 ? 1 : -1;
      updatedHistory.add(newFuelPrice);
      if (updatedHistory.length > 20) updatedHistory.removeAt(0);
    }

    var updatedDistrictGenerators = <String, List<GeneratorState>>{};
    double totalFuelBurnedThisTick = 0.0;
    double totalAmpsProduced = 0.0;
    double employeeRepairCosts = 0.0;

    double efficiencyMultiplier = 1.0 - (currentProfile.globalFuelEfficiencyLevel * 0.05);

    for (var entry in state.districtGenerators.entries) {
      String districtId = entry.key;
      List<GeneratorState> gens = entry.value;
      var updatedGens = <GeneratorState>[];

      for (var gen in gens) {
        bool isRunning = gen.isRunning;
        double newHealth = gen.currentHealth;

        if (isRunning && currentProfile.fuelReservesLiters > 0 && newHealth > 0.0) {
          final double fuelBurnPerSecond = (gen.fuelConsumptionPerHour * efficiencyMultiplier) / 3600.0;
          totalFuelBurnedThisTick += fuelBurnPerSecond;
          double structuralWear = currentHeatwaveStatus ? 0.005 : 0.001;
          newHealth = (newHealth - structuralWear).clamp(0.0, 1.0);
          totalAmpsProduced += gen.capacityAmps;
        }

        if (newHealth <= 0.0) {
          isRunning = false;

          if (currentProfile.hasTechnician && (currentProfile.balanceIqd - employeeRepairCosts) >= 45000) {
            employeeRepairCosts += 45000;
            newHealth = 1.0;
            isRunning = true;
          }
        }

        updatedGens.add(gen.copyWith(
          currentHealth: newHealth,
          isRunning: isRunning,
        ));
      }
      updatedDistrictGenerators[districtId] = updatedGens;
    }

    double remainingFuel = currentProfile.fuelReservesLiters - totalFuelBurnedThisTick;
    if (remainingFuel < 0) remainingFuel = 0;

    double autoFuelCost = 0.0;
    if (currentProfile.hasFuelDriver) {
      if (remainingFuel < (currentProfile.maxFuelCapacity * 0.2) && newFuelPrice <= 600.0) {
        double litersToBuy = currentProfile.maxFuelCapacity - remainingFuel;
        double costToBuy = litersToBuy * newFuelPrice;

        if (currentProfile.balanceIqd >= costToBuy) {
          autoFuelCost = costToBuy;
          remainingFuel += litersToBuy;
        }
      }
    }

    double salaryDeductions = 0.0;
    if (currentProfile.hasTechnician) salaryDeductions += 50.0;
    if (currentProfile.hasFuelDriver) salaryDeductions += 50.0;

    int newCustomers = currentProfile.totalCustomers;
    int currentCampaignTime = state.campaignTimeRemaining;
    String currentCampaignName = state.activeCampaignName;
    double currentChance = state.customerAttractionChance;

    if (currentCampaignTime > 0) {
      currentCampaignTime--;
      if (_random.nextDouble() < currentChance) newCustomers++;
      if (currentCampaignTime == 0) {
        currentCampaignName = "None";
        currentChance = 0.0;
      }
    }

    // --- DISTRICT LOGIC MULTIPLIERS ---
    double districtIncomeMultiplier = 1.0;
    double districtDemandMultiplier = 1.0;

    if (currentProfile.currentDistrict == 'karrada') {
      districtIncomeMultiplier = 2.0; // Rich area, double income
      districtDemandMultiplier = 1.2; // 20% more power needed
    } else if (currentProfile.currentDistrict == 'mansour') {
      districtIncomeMultiplier = 3.0; // VIP area, triple income
      districtDemandMultiplier = 1.5; // 50% more power needed
    }

    bool isNight = newHour >= 18 || newHour < 6;
    double baseDemand = isNight ? (ampsPerCustomer * 2) : ampsPerCustomer;
    double demandPerCustomer = baseDemand * districtDemandMultiplier;
    double totalAmpsDemanded = newCustomers * demandPerCustomer;

    if (currentWasta) {
      totalAmpsDemanded += 25.0;
    }

    double earnings = 0.0;
    double newReputation = currentProfile.reputationStars;

    if (totalAmpsProduced > 0) {
      if (totalAmpsProduced >= totalAmpsDemanded) {
        double prestigeBonusMultiplier = 1.0 + (state.prestigeLevel * 0.25);
        earnings = (newCustomers * demandPerCustomer * iqdPerAmpPerTick) * prestigeBonusMultiplier * districtIncomeMultiplier;
        newReputation = (newReputation + 0.001).clamp(1.0, 5.0);
      } else {
        double workingRatio = totalAmpsProduced / totalAmpsDemanded;
        earnings = totalAmpsProduced * iqdPerAmpPerTick * (1.0 + state.prestigeLevel * 0.25) * districtIncomeMultiplier;
        newReputation = (newReputation - (0.005 * (1.0 - workingRatio))).clamp(1.0, 5.0);

        // MANSOUR ZERO-TOLERANCE PENALTY
        if (currentProfile.currentDistrict == 'mansour' && newCustomers > 0) {
          // If power drops even a little bit in Mansour, customers instantly leave!
          if (_random.nextDouble() < 0.3) {
            newCustomers -= 1;
            print("MANSOUR PENALTY: Customer left due to low power!");
          }
        }
      }
    } else {
      newReputation = (newReputation - 0.01).clamp(1.0, 5.0);
    }

    double netCashflow = earnings - employeeRepairCosts - autoFuelCost - salaryDeductions;

    int newLevel = currentProfile.level;
    double bonusBalance = 0.0;
    int bonusGD = 0;
    double newMaxFuel = currentProfile.maxFuelCapacity;

    if (newCustomers >= getCustomersNeededForNextLevel(newLevel) && newReputation >= 3.0) {
      newLevel++;
      bonusBalance = 250000.0;
      bonusGD = 5;
      newMaxFuel += 2000.0;
    }

    state = state.copyWith(
      districtGenerators: updatedDistrictGenerators,
      currentMarketFuelPrice: newFuelPrice,
      priceTrend: currentTrend,
      priceHistory: updatedHistory,
      activeCampaignName: state.activeCampaignName,
      campaignTimeRemaining: state.campaignTimeRemaining,
      customerAttractionChance: state.customerAttractionChance,
      activeEventDialog: newEventDialog,
      isHeatwaveActive: currentHeatwaveStatus,
      heatwaveTimeRemaining: currentHeatwaveTimer,
      inGameHour: newHour,
      inGameMinute: newMin,
      hasActiveWasta: currentWasta,
      profile: currentProfile.copyWith(
        level: newLevel,
        maxFuelCapacity: newMaxFuel,
        goldenDinar: currentProfile.goldenDinar + bonusGD,
        fuelReservesLiters: remainingFuel,
        balanceIqd: max(0.0, currentProfile.balanceIqd + netCashflow + bonusBalance),
        totalCustomers: newCustomers,
        reputationStars: newReputation,
      ),
    );
  }

  void clearActiveEvent() {
    state = state.copyWith(activeEventDialog: const GameEvent(title: "", description: "", icon: Icons.error, color: Colors.black));
  }

  void dismissOfflineReport() {
    state = state.copyWith(clearOfflineReport: true);
  }

  void toggleGenerator(String id) {
    String currentDist = state.profile.currentDistrict;
    List<GeneratorState> currentGens = state.districtGenerators[currentDist] ?? [];

    var updatedGens = currentGens.map((gen) {
      if (gen.id == id && gen.currentHealth > 0.0) return gen.copyWith(isRunning: !gen.isRunning);
      return gen;
    }).toList();

    var newMap = Map<String, List<GeneratorState>>.from(state.districtGenerators);
    newMap[currentDist] = updatedGens;

    state = state.copyWith(districtGenerators: newMap);
    _syncToFirebase();
  }

  void repairGenerator(String id, double structuralCost) {
    if (state.profile.balanceIqd >= structuralCost) {
      String currentDist = state.profile.currentDistrict;
      List<GeneratorState> currentGens = state.districtGenerators[currentDist] ?? [];

      var updatedGens = currentGens.map((gen) {
        return gen.id == id ? gen.copyWith(currentHealth: 1.0, isRunning: true) : gen;
      }).toList();

      var newMap = Map<String, List<GeneratorState>>.from(state.districtGenerators);
      newMap[currentDist] = updatedGens;

      state = state.copyWith(
        profile: state.profile.copyWith(balanceIqd: state.profile.balanceIqd - structuralCost),
        districtGenerators: newMap,
      );
      _syncToFirebase();
    }
  }

  void startMarketingCampaign(String name, double cost, int durationSeconds, double chancePerSecond) {
    if (state.profile.balanceIqd >= cost && state.campaignTimeRemaining == 0) {
      state = state.copyWith(
        activeCampaignName: name,
        campaignTimeRemaining: durationSeconds,
        customerAttractionChance: chancePerSecond,
        profile: state.profile.copyWith(balanceIqd: state.profile.balanceIqd - cost),
      );
      _syncToFirebase();
    }
  }

  void buyGenerator(String modelName, double cost, double amps, double fuelBurn) {
    if (state.profile.balanceIqd >= cost) {
      String currentDist = state.profile.currentDistrict;
      List<GeneratorState> currentGens = state.districtGenerators[currentDist] ?? [];

      final newBalance = state.profile.balanceIqd - cost;

      final int index = currentGens.length;
      final int col = index % 3;
      final int row = index ~/ 3;

      final double spawnX = 100.0 + (col * 240.0);
      final double spawnY = 200.0 + (row * 180.0);

      final newGen = GeneratorState(
        id: "gen_${DateTime.now().millisecondsSinceEpoch}",
        modelName: modelName,
        capacityAmps: amps,
        fuelConsumptionPerHour: fuelBurn,
        currentHealth: 1.0,
        gridX: spawnX,
        gridY: spawnY,
        isRunning: true,
      );

      var newMap = Map<String, List<GeneratorState>>.from(state.districtGenerators);
      newMap[currentDist] = [...currentGens, newGen];

      state = state.copyWith(
        profile: state.profile.copyWith(balanceIqd: newBalance),
        districtGenerators: newMap,
      );
      _syncToFirebase();
    }
  }

  void purchaseFuel(double liters) {
    final totalCost = liters * state.currentMarketFuelPrice;
    final maxAllowedToBuy = state.profile.maxFuelCapacity - state.profile.fuelReservesLiters;
    final actualLitersToBuy = liters > maxAllowedToBuy ? maxAllowedToBuy : liters;
    final actualCost = actualLitersToBuy * state.currentMarketFuelPrice;

    if (state.profile.balanceIqd >= actualCost && actualLitersToBuy > 0) {
      state = state.copyWith(
        profile: state.profile.copyWith(
          balanceIqd: state.profile.balanceIqd - actualCost,
          fuelReservesLiters: state.profile.fuelReservesLiters + actualLitersToBuy,
        ),
      );
      _syncToFirebase();
    }
  }

  void unlockDistrict(String districtId, double costIqd) {
    if (state.profile.balanceIqd >= costIqd && !state.profile.unlockedDistricts.contains(districtId)) {
      final newUnlocked = List<String>.from(state.profile.unlockedDistricts)..add(districtId);
      state = state.copyWith(
          profile: state.profile.copyWith(
            balanceIqd: state.profile.balanceIqd - costIqd,
            unlockedDistricts: newUnlocked,
            currentDistrict: districtId, // Automatically travel there upon purchase
          )
      );
      _syncToFirebase();
    }
  }

  void travelToDistrict(String districtId) {
    if (state.profile.unlockedDistricts.contains(districtId) && state.profile.currentDistrict != districtId) {
      state = state.copyWith(
          profile: state.profile.copyWith(currentDistrict: districtId)
      );
      _syncToFirebase();
    }
  }

  void manualSave() {
    _syncToFirebase();
  }

  Future<void> hardReset() async {
    state = _initialState();
    _syncToFirebase();
  }

  void hireTechnician() {
    double hiringBonus = 150000;
    if (state.profile.balanceIqd >= hiringBonus && !state.profile.hasTechnician) {
      state = state.copyWith(
          profile: state.profile.copyWith(
            balanceIqd: state.profile.balanceIqd - hiringBonus,
            hasTechnician: true,
          )
      );
      _syncToFirebase();
    }
  }

  void upgradeFuelEfficiency() {
    int currentLevel = state.profile.globalFuelEfficiencyLevel;
    int maxLevel = 10;
    int costGD = (currentLevel + 1) * 3;

    if (state.profile.goldenDinar >= costGD && currentLevel < maxLevel) {
      state = state.copyWith(
          profile: state.profile.copyWith(
            goldenDinar: state.profile.goldenDinar - costGD,
            globalFuelEfficiencyLevel: currentLevel + 1,
          )
      );
      _syncToFirebase();
    }
  }

  void hireFuelDriver() {
    double hiringBonus = 200000;
    if (state.profile.balanceIqd >= hiringBonus && !state.profile.hasFuelDriver) {
      state = state.copyWith(
          profile: state.profile.copyWith(
            balanceIqd: state.profile.balanceIqd - hiringBonus,
            hasFuelDriver: true,
          )
      );
      _syncToFirebase();
    }
  }

  @override
  void dispose() {
    _gameLoopTimer?.cancel();
    _autoSaveTimer?.cancel();
    super.dispose();
  }
}

final gameEconomyProvider = StateNotifierProvider<GameEconomyNotifier, GameStateContainer>((ref) {
  return GameEconomyNotifier();
});