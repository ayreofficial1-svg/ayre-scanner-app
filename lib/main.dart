import 'package:flutter/material.dart';

import 'package:ayre_scanner/app/app.dart';
import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppLifecycleService.instance.init();
  runApp(const AyreScannerApp());
}
