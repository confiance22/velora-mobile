import 'package:flutter/foundation.dart';

final ValueNotifier<bool> offlineNotifier = ValueNotifier<bool>(false);

void setOffline(bool offline) {
  if (offlineNotifier.value != offline) offlineNotifier.value = offline;
}
