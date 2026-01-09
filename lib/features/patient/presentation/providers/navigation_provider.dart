import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tab index provider for main navigation
/// 0 = Dashboard, 1 = Patients, 2 = Devices, 3 = Chat, 4 = Settings
final mainTabIndexProvider = StateProvider<int>((ref) => 0);

/// Tab indices as constants for clarity
class MainTabIndex {
  static const int dashboard = 0;
  static const int patients = 1;
  static const int devices = 2;
  static const int chat = 3;
  static const int settings = 4;
}
