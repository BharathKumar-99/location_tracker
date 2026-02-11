import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:intl/intl.dart';
import 'package:location_tracker/core/background_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScheduleTrackingViewmodel extends ChangeNotifier {
  DateTime? startDate;
  DateTime? endDate;
  int intervalMinutes = 5;
  bool isRunning = false;

  final dateFormat = DateFormat("dd MMM yyyy, hh:mm a");

  ScheduleTrackingViewmodel() {
    loadState();
  }

  void updateInterval(double v) {
    intervalMinutes = v.toInt();
    notifyListeners();
  }

  Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    isRunning = prefs.getBool('tracking_running') ?? false;
    notifyListeners();
  }

  Future<void> pickDateTime(bool isStart, BuildContext context) async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
      initialDate: now,
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );

    if (time == null) return;

    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (isStart) {
      startDate = selected;
    } else {
      endDate = selected;
    }
    notifyListeners();
  }

  Future<void> startTracking(BuildContext context) async {
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select start and end time")),
      );
      return;
    }

    if (endDate!.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("End time must be after start time")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('startTime', startDate!.millisecondsSinceEpoch);
    await prefs.setInt('endTime', endDate!.millisecondsSinceEpoch);
    await prefs.setInt('interval', intervalMinutes);
    await prefs.setBool('tracking_running', true);
    BackgroundServices backgroundServices = BackgroundServices();
    await backgroundServices.initializeService();

    isRunning = true;
    notifyListeners();
  }

  Future<void> stopTracking() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tracking_running', false);

    // Stop foreground service
    // flutter_background_service provides this
    FlutterBackgroundService().invoke("stopService");

    isRunning = false;
    notifyListeners();
  }

  Widget buildPicker({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(value),
          ),
        ),
      ],
    );
  }
}
