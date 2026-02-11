import 'package:flutter/material.dart';
import 'package:location_tracker/features/history_screen/viewmodel/history_screen_viewmodel.dart';
import 'package:provider/provider.dart';

class LocationHistoryScreen extends StatefulWidget {
  const LocationHistoryScreen({super.key});

  @override
  State<LocationHistoryScreen> createState() => _LocationHistoryScreenState();
}

class _LocationHistoryScreenState extends State<LocationHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HistoryScreenViewmodel>(
      create: (context) => HistoryScreenViewmodel(),
      child: Consumer<HistoryScreenViewmodel>(
        builder: (context, viewmodel, w) {
          return Scaffold( 
            appBar: AppBar(title: const Text("Location History")),
            body: FutureBuilder<List<Map<String, dynamic>>>(
              future: viewmodel.historyFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No history available"));
                }

                final data = snapshot.data!;

                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.location_on),
                        title: Text(
                          "${item['latitude']}, ${item['longitude']}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "🕒 ${viewmodel.formatTime(item['timestamp'])}",
                            ),
                            if (item['remark'] != null)
                              Text("📝 ${item['remark']}"),
                            if (item['address'] != null)
                              Text("🏠 ${item['address']}"),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
