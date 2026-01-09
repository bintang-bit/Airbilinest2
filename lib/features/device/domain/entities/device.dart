import 'package:equatable/equatable.dart';

/// Device status enum
enum DeviceStatus {
  online,
  offline,
  idle,
  active,
  maintenance,
  error,
}

/// Session status for phototherapy
enum SessionStatus {
  idle,
  active,
  paused,
  stopped,
  aborted,
}

/// Device entity for domain layer
class Device extends Equatable {
  final String id;
  final String serialNumber;
  final String name;
  final String model;
  final DeviceStatus status;
  final String? hospitalId;
  final String? wardId;
  final String? bedNumber;
  final String? currentPatientId;
  final String? currentPatientName;
  final String? currentSessionId;
  final DateTime? lastTelemetryAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Device({
    required this.id,
    required this.serialNumber,
    required this.name,
    required this.model,
    required this.status,
    this.hospitalId,
    this.wardId,
    this.bedNumber,
    this.currentPatientId,
    this.currentPatientName,
    this.currentSessionId,
    this.lastTelemetryAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if device is available for new session
  bool get isAvailable =>
      status == DeviceStatus.online || status == DeviceStatus.idle;

  /// Check if device is currently in use
  bool get isInUse => status == DeviceStatus.active;

  /// Get status display name
  String get statusDisplayName {
    switch (status) {
      case DeviceStatus.online:
        return 'Online';
      case DeviceStatus.offline:
        return 'Offline';
      case DeviceStatus.idle:
        return 'Idle';
      case DeviceStatus.active:
        return 'Active';
      case DeviceStatus.maintenance:
        return 'Maintenance';
      case DeviceStatus.error:
        return 'Error';
    }
  }

  @override
  List<Object?> get props => [
        id,
        serialNumber,
        name,
        status,
        currentSessionId,
      ];

  Device copyWith({
    String? id,
    String? serialNumber,
    String? name,
    String? model,
    DeviceStatus? status,
    String? hospitalId,
    String? wardId,
    String? bedNumber,
    String? currentPatientId,
    String? currentPatientName,
    String? currentSessionId,
    DateTime? lastTelemetryAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Device(
      id: id ?? this.id,
      serialNumber: serialNumber ?? this.serialNumber,
      name: name ?? this.name,
      model: model ?? this.model,
      status: status ?? this.status,
      hospitalId: hospitalId ?? this.hospitalId,
      wardId: wardId ?? this.wardId,
      bedNumber: bedNumber ?? this.bedNumber,
      currentPatientId: currentPatientId ?? this.currentPatientId,
      currentPatientName: currentPatientName ?? this.currentPatientName,
      currentSessionId: currentSessionId ?? this.currentSessionId,
      lastTelemetryAt: lastTelemetryAt ?? this.lastTelemetryAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Device telemetry data
class DeviceTelemetry extends Equatable {
  final String deviceId;
  final double intensity; // μW/cm²
  final double temperature; // °C
  final double targetIntensity;
  final Duration sessionDuration;
  final Duration targetDuration;
  final SessionStatus sessionStatus;
  final bool isConnected;
  final DateTime timestamp;
  final List<DeviceAlert> alerts;

  const DeviceTelemetry({
    required this.deviceId,
    required this.intensity,
    required this.temperature,
    required this.targetIntensity,
    required this.sessionDuration,
    required this.targetDuration,
    required this.sessionStatus,
    required this.isConnected,
    required this.timestamp,
    this.alerts = const [],
  });

  /// Check if intensity is below minimum
  bool get isLowIntensity => intensity < 25;

  /// Check if temperature is high
  bool get isHighTemperature => temperature > 39;

  /// Get session progress (0-1)
  double get sessionProgress {
    if (targetDuration.inSeconds == 0) return 0;
    return (sessionDuration.inSeconds / targetDuration.inSeconds).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [deviceId, intensity, temperature, timestamp];
}

/// Device alert
class DeviceAlert extends Equatable {
  final String id;
  final String type; // 'low_intensity', 'high_temperature', 'connection_lost'
  final String message;
  final String severity; // 'info', 'warning', 'critical'
  final DateTime timestamp;
  final bool isAcknowledged;

  const DeviceAlert({
    required this.id,
    required this.type,
    required this.message,
    required this.severity,
    required this.timestamp,
    this.isAcknowledged = false,
  });

  @override
  List<Object?> get props => [id, type, severity, timestamp];
}

/// Phototherapy session entity
class PhototherapySession extends Equatable {
  final String id;
  final String deviceId;
  final String patientId;
  final String patientName;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final Duration targetDuration;
  final Duration actualDuration;
  final double initialIntensity;
  final double? finalIntensity;
  final double? preTreatmentTsb;
  final double? postTreatmentTsb;
  final String? startedByUserId;
  final String? startedByUserName;
  final String? stoppedByUserId;
  final String? stoppedByUserName;
  final String? stopReason;
  final String? notes;
  final List<SessionPauseEvent> pauseEvents;

  const PhototherapySession({
    required this.id,
    required this.deviceId,
    required this.patientId,
    required this.patientName,
    required this.status,
    required this.startedAt,
    this.endedAt,
    required this.targetDuration,
    required this.actualDuration,
    required this.initialIntensity,
    this.finalIntensity,
    this.preTreatmentTsb,
    this.postTreatmentTsb,
    this.startedByUserId,
    this.startedByUserName,
    this.stoppedByUserId,
    this.stoppedByUserName,
    this.stopReason,
    this.notes,
    this.pauseEvents = const [],
  });

  /// Calculate TSB reduction
  double? get tsbReduction {
    if (preTreatmentTsb != null && postTreatmentTsb != null) {
      return preTreatmentTsb! - postTreatmentTsb!;
    }
    return null;
  }

  /// Calculate TSB reduction percentage
  double? get tsbReductionPercent {
    if (preTreatmentTsb != null && tsbReduction != null) {
      return (tsbReduction! / preTreatmentTsb!) * 100;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, deviceId, patientId, status, startedAt];
}

/// Pause event during session
class SessionPauseEvent extends Equatable {
  final DateTime pausedAt;
  final DateTime? resumedAt;
  final String reason;
  final String pausedByUserId;
  final String pausedByUserName;

  const SessionPauseEvent({
    required this.pausedAt,
    this.resumedAt,
    required this.reason,
    required this.pausedByUserId,
    required this.pausedByUserName,
  });

  Duration get pauseDuration {
    final end = resumedAt ?? DateTime.now();
    return end.difference(pausedAt);
  }

  @override
  List<Object?> get props => [pausedAt, resumedAt, reason];
}
