import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../history_screen/presentation/history_screen.dart';
import '../viewmodel/schedule_tracking_viewmodel.dart';

class ScheduleTrackingScreen extends StatelessWidget {
  const ScheduleTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ScheduleTrackingViewmodel>(
      create: (context) => ScheduleTrackingViewmodel(),
      child: Consumer<ScheduleTrackingViewmodel>(
        builder: (context, viewModel, wid) {
          return Scaffold(
            appBar: AppBar(title: const Text("Scheduled Tracking")),
            floatingActionButton: FloatingActionButton(
              backgroundColor: viewModel.isRunning ? Colors.red : Colors.green,
              onPressed: () => viewModel.isRunning
                  ? viewModel.stopTracking()
                  : viewModel.startTracking(context),
              child: Icon(viewModel.isRunning ? Icons.stop : Icons.play_arrow),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  viewModel.buildPicker(
                    title: "Start Time",
                    value: viewModel.startDate == null
                        ? "Select"
                        : viewModel.dateFormat.format(viewModel.startDate!),
                    onTap: () => viewModel.pickDateTime(true, context),
                  ),
                  const SizedBox(height: 16),
                  viewModel.buildPicker(
                    title: "End Time",
                    value: viewModel.endDate == null
                        ? "Select"
                        : viewModel.dateFormat.format(viewModel.endDate!),
                    onTap: () => viewModel.pickDateTime(false, context),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "Interval (minutes)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    min: 1,
                    max: 60,
                    divisions: 59,
                    value: viewModel.intervalMinutes.toDouble(),
                    label: "${viewModel.intervalMinutes} min",
                    onChanged: (v) => viewModel.updateInterval(v),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Icon(
                        viewModel.isRunning
                            ? Icons.location_on
                            : Icons.location_off,
                        color: viewModel.isRunning ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        viewModel.isRunning
                            ? "Tracking is RUNNING"
                            : "Tracking is STOPPED",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: viewModel.isRunning
                              ? Colors.green
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LocationHistoryScreen(),
                        ),
                      );
                    },
                    child: Text('View History'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
