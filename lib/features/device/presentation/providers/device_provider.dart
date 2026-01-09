import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/device.dart';

/// Mock device data for demo
final List<Device> _mockDevices = [
  Device(
    id: 'd-001',
    serialNumber: 'PT-2026-001',
    name: 'Phototherapy Unit 1',
    model: 'AirBili Pro',
    status: DeviceStatus.active,
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-01',
    currentPatientId: 'p-002',
    currentPatientName: 'Baby Siti',
    currentSessionId: 'session-001',
    lastTelemetryAt: DateTime.now(),
    createdAt: DateTime.now().subtract(const Duration(days: 365)),
    updatedAt: DateTime.now(),
  ),
  Device(
    id: 'd-002',
    serialNumber: 'PT-2026-002',
    name: 'Phototherapy Unit 2',
    model: 'AirBili Pro',
    status: DeviceStatus.online,
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-02',
    lastTelemetryAt: DateTime.now(),
    createdAt: DateTime.now().subtract(const Duration(days: 300)),
    updatedAt: DateTime.now(),
  ),
  Device(
    id: 'd-003',
    serialNumber: 'PT-2026-003',
    name: 'Phototherapy Unit 3',
    model: 'AirBili Standard',
    status: DeviceStatus.offline,
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-03',
    lastTelemetryAt: DateTime.now().subtract(const Duration(hours: 2)),
    createdAt: DateTime.now().subtract(const Duration(days: 200)),
    updatedAt: DateTime.now(),
  ),
  Device(
    id: 'd-004',
    serialNumber: 'PT-2026-004',
    name: 'Phototherapy Unit 4',
    model: 'AirBili Pro',
    status: DeviceStatus.idle,
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-04',
    lastTelemetryAt: DateTime.now(),
    createdAt: DateTime.now().subtract(const Duration(days: 150)),
    updatedAt: DateTime.now(),
  ),
  Device(
    id: 'd-005',
    serialNumber: 'PT-2026-005',
    name: 'Phototherapy Unit 5',
    model: 'AirBili Standard',
    status: DeviceStatus.maintenance,
    hospitalId: 'hospital-001',
    wardId: 'ward-nicu',
    bedNumber: 'NICU-05',
    lastTelemetryAt: DateTime.now().subtract(const Duration(days: 1)),
    createdAt: DateTime.now().subtract(const Duration(days: 100)),
    updatedAt: DateTime.now(),
  ),
];

/// Devices provider
final devicesProvider = FutureProvider<List<Device>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 600));
  return _mockDevices;
});

/// Device by ID provider
final deviceByIdProvider =
    FutureProvider.family<Device?, String>((ref, id) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return _mockDevices.cast<Device?>().firstWhere(
        (d) => d?.id == id,
        orElse: () => null,
      );
});

/// Device filter state
final deviceFilterProvider = StateProvider<String>((ref) => 'all');

/// Filtered devices
final filteredDevicesProvider = Provider<List<Device>>((ref) {
  final devicesAsync = ref.watch(devicesProvider);
  final filter = ref.watch(deviceFilterProvider);

  return devicesAsync.when(
    data: (devices) {
      switch (filter) {
        case 'online':
          return devices
              .where((d) =>
                  d.status == DeviceStatus.online ||
                  d.status == DeviceStatus.active ||
                  d.status == DeviceStatus.idle)
              .toList();
        case 'offline':
          return devices.where((d) => d.status == DeviceStatus.offline).toList();
        case 'active':
          return devices.where((d) => d.status == DeviceStatus.active).toList();
        default:
          return devices;
      }
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Device summary counts
final deviceSummaryProvider = Provider<Map<String, int>>((ref) {
  final devicesAsync = ref.watch(devicesProvider);

  return devicesAsync.when(
    data: (devices) {
      int online = 0;
      int offline = 0;
      int active = 0;
      int idle = 0;

      for (final device in devices) {
        switch (device.status) {
          case DeviceStatus.online:
            online++;
            break;
          case DeviceStatus.offline:
            offline++;
            break;
          case DeviceStatus.active:
            active++;
            break;
          case DeviceStatus.idle:
            idle++;
            break;
          default:
            break;
        }
      }

      return {
        'online': online,
        'offline': offline,
        'active': active,
        'idle': idle,
        'total': devices.length,
      };
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

/// Mock telemetry provider (simulates real-time data)
final deviceTelemetryProvider =
    StreamProvider.family<DeviceTelemetry, String>((ref, deviceId) async* {
  // Simulate MQTT telemetry stream
  while (true) {
    await Future.delayed(const Duration(seconds: 3));
    
    yield DeviceTelemetry(
      deviceId: deviceId,
      intensity: 32.5 + (DateTime.now().second % 5),
      temperature: 37.2 + (DateTime.now().second % 3) * 0.1,
      targetIntensity: 35.0,
      sessionDuration: Duration(
        hours: 2,
        minutes: DateTime.now().minute,
      ),
      targetDuration: const Duration(hours: 6),
      sessionStatus: SessionStatus.active,
      isConnected: true,
      timestamp: DateTime.now(),
      alerts: [],
    );
  }
});
