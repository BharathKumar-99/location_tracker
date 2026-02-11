import 'dart:async';

import 'package:flutter/material.dart';
import 'package:location_tracker/core/db/app_database.dart';

class HistoryScreenViewmodel extends ChangeNotifier {
  late Future<List<Map<String, dynamic>>> historyFuture;

  HistoryScreenViewmodel() {
    historyFuture = AppDatabase.instance.getAllLocationHistory();
    Timer.periodic(Duration(seconds: 5), (timer) {
      historyFuture = AppDatabase.instance.getAllLocationHistory();
    });
  }

  String formatTime(int millis) {
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    return "${dt.day}/${dt.month}/${dt.year} "
        "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')}";
  }
}
