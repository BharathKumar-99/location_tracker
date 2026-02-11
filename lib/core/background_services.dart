import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db/app_database.dart';

class BackgroundServices {
  Future<void> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Location services disabled");
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permission permanently denied");
    }
  }

  Future<void> requestNotificationPermissions(BuildContext context) async {
    final PermissionStatus status = await Permission.notification.status;

    if (status.isDenied) {
      await Permission.notification.request();
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Notification permission permanently denied. Enable it in settings.',
          ),
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () => openAppSettings(),
          ),
        ),
      );
    } else if (status.isGranted) {
      debugPrint('Notification permissions granted');
    }
  }

  Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        foregroundServiceNotificationId: 999,
        initialNotificationTitle: "Scheduled Location Tracking",
        initialNotificationContent: "Tracking location in background",
      ),
      iosConfiguration: IosConfiguration(autoStart: false),
    );

    service.startService();
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  SharedPreferences preferences = await SharedPreferences.getInstance();
  await preferences.reload();
  final log = preferences.getStringList('log') ?? <String>[];
  log.add(DateTime.now().toIso8601String());
  await preferences.setStringList('log', log);

  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  // Allow UI to stop the service
  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  final prefs = await SharedPreferences.getInstance();

  final startTime = prefs.getInt('startTime');
  final endTime = prefs.getInt('endTime');
  final intervalMinutes = prefs.getInt('interval') ?? 5;

  if (startTime == null || endTime == null) {
    service.stopSelf();
    return;
  }

  Timer.periodic(Duration(minutes: intervalMinutes), (timer) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    if (now < startTime) return;

    if (now > endTime) {
      timer.cancel();
      service.stopSelf();
      return;
    }

    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(accuracy: LocationAccuracy.high),
      );

      final db = await AppDatabase.instance.database;

      await db.insert('location_logs', {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': now,
        'remark': 'scheduled',
      });
    } catch (e) {
      debugPrint("Background error: $e");
    }
  });
}
