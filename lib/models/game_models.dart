import 'package:flutter/foundation.dart';

@immutable
class GeneratorState {
  final String id;
  final String modelName;
  final double capacityAmps;
  final double fuelConsumptionPerHour;
  final double currentHealth; // 0.0 to 1.0
  final double gridX;
  final double gridY;
  final bool isRunning;

  const GeneratorState({
    required this.id,
    required this.modelName,
    required this.capacityAmps,
    required this.fuelConsumptionPerHour,
    required this.currentHealth,
    required this.gridX,
    required this.gridY,
    required this.isRunning,
  });

  GeneratorState copyWith({
    String? id,
    String? modelName,
    double? capacityAmps,
    double? fuelConsumptionPerHour,
    double? currentHealth,
    double? gridX,
    double? gridY,
    bool? isRunning,
  }) {
    return GeneratorState(
      id: id ?? this.id,
      modelName: modelName ?? this.modelName,
      capacityAmps: capacityAmps ?? this.capacityAmps,
      fuelConsumptionPerHour: fuelConsumptionPerHour ?? this.fuelConsumptionPerHour,
      currentHealth: currentHealth ?? this.currentHealth,
      gridX: gridX ?? this.gridX,
      gridY: gridY ?? this.gridY,
      isRunning: isRunning ?? this.isRunning,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'modelName': modelName,
      'capacityAmps': capacityAmps,
      'fuelConsumptionPerHour': fuelConsumptionPerHour,
      'currentHealth': currentHealth,
      'gridX': gridX,
      'gridY': gridY,
      'isRunning': isRunning,
    };
  }

  factory GeneratorState.fromMap(Map<String, dynamic> map) {
    return GeneratorState(
      id: map['id'] ?? '',
      modelName: map['modelName'] ?? '',
      capacityAmps: (map['capacityAmps'] as num).toDouble(),
      fuelConsumptionPerHour: (map['fuelConsumptionPerHour'] as num).toDouble(),
      currentHealth: (map['currentHealth'] as num).toDouble(),
      gridX: (map['gridX'] as num).toDouble(),
      gridY: (map['gridY'] as num).toDouble(),
      isRunning: map['isRunning'] ?? false,
    );
  }
}

@immutable
class PlayerProfile {
  final String uid;
  final int level;
  final double balanceIqd;
  final int goldenDinar;
  final double fuelReservesLiters;
  final double maxFuelCapacity;
  final int totalCustomers;
  final double reputationStars; // 1.0 to 5.0

  const PlayerProfile({
    required this.uid,
    required this.level,
    required this.balanceIqd,
    required this.goldenDinar,
    required this.fuelReservesLiters,
    required this.maxFuelCapacity,
    required this.totalCustomers,
    required this.reputationStars,
  });

  PlayerProfile copyWith({
    String? uid,
    int? level,
    double? balanceIqd,
    int? goldenDinar,
    double? fuelReservesLiters,
    double? maxFuelCapacity,
    int? totalCustomers,
    double? reputationStars,
  }) {
    return PlayerProfile(
      uid: uid ?? this.uid,
      level: level ?? this.level,
      balanceIqd: balanceIqd ?? this.balanceIqd,
      goldenDinar: goldenDinar ?? this.goldenDinar,
      fuelReservesLiters: fuelReservesLiters ?? this.fuelReservesLiters,
      maxFuelCapacity: maxFuelCapacity ?? this.maxFuelCapacity,
      totalCustomers: totalCustomers ?? this.totalCustomers,
      reputationStars: reputationStars ?? this.reputationStars,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'level': level,
      'balanceIqd': balanceIqd,
      'goldenDinar': goldenDinar,
      'fuelReservesLiters': fuelReservesLiters,
      'maxFuelCapacity': maxFuelCapacity,
      'totalCustomers': totalCustomers,
      'reputationStars': reputationStars,
    };
  }

  factory PlayerProfile.fromMap(Map<String, dynamic> map) {
    return PlayerProfile(
      uid: map['uid'] ?? '',
      level: map['level'] ?? 1,
      balanceIqd: (map['balanceIqd'] as num).toDouble(),
      goldenDinar: map['goldenDinar'] ?? 0,
      fuelReservesLiters: (map['fuelReservesLiters'] as num).toDouble(),
      maxFuelCapacity: (map['maxFuelCapacity'] as num).toDouble(),
      totalCustomers: map['totalCustomers'] ?? 0,
      reputationStars: (map['reputationStars'] as num).toDouble(),
    );
  }
}