import 'package:flutter/foundation.dart';

/// Shared navigation state for FLUMEA's main tabs.
class FlumeaNavigationController {
  static final ValueNotifier<int> index = ValueNotifier<int>(0);
  static final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  static void notifyDataChanged() {
    dataVersion.value++;
  }
}
