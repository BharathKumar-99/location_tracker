import 'dart:async';
import 'package:location_tracker/core/background_services.dart';
import 'package:location_tracker/features/schedule_screen/presentation/schedule_tracking_screen.dart';
import 'package:flutter/material.dart';
import 'core/db/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    BackgroundServices backgroundServices = BackgroundServices();
    backgroundServices.requestNotificationPermissions(context);
    backgroundServices.requestLocationPermission();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: ScheduleTrackingScreen());
  }
}
