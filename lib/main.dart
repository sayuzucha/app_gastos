import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/di/app_di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  AppDI.init();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const GastosApp(),
    ),
  );
}