import 'package:flutter/material.dart';
import '../../models/place.dart';
import '../../models/stop.dart';
import '../../services/firestore_service.dart';
import '../../core/utils/map_launcher.dart';

class DistrictPlansPage extends StatefulWidget {
  final String district;
  const DistrictPlansPage({super.key, required this.district});

  @override
  State<DistrictPlansPage> createState() => _DistrictPlansPageState();
}

class _DistrictPlansPageState extends State<DistrictPlansPage> {
  final _fs = FirestoreService();
  late Future<List<Stop>> _stopsFuture;

  @override
  void initState() {
    super.initState();
    _stopsFuture = _fs.getStopsForDistrict(widget.district);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.district} – Day Plan')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Stop>>(
              future: _stopsFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final stops = snap.data ?? [];
                if (stops.isEmpty) {
                  return const Center(child: Text('No plan yet. Add stops in Firestore.'));
                }
                return ListView(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('Recommended Day Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    for (final s in stops)
                      ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text('${s.time} – ${s.name}'),
                        subtitle: Text('(${s.lat.toStringAsFixed(4)}, ${s.lng.toStringAsFixed(4)})'),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: FilledButton.icon(
                        onPressed: () => openInGoogleMaps(stops),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Open Full Route in Google Maps'),
                      ),
                    ),
                    const Divider(),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                      child: Text('Approved Places', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                    StreamBuilder<List<Place>>(
                      stream: _fs.streamApprovedPlaces(widget.district),
                      builder: (context, ps) {
                        if (ps.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: LinearProgressIndicator(),
                          );
                        }
                        final places = ps.data ?? [];
                        if (places.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text('No approved places yet.'),
                          );
                        }
                        return Column(
                          children: [
                            for (final p in places)
                              ListTile(
                                leading: const Icon(Icons.location_on_outlined),
                                title: Text(p.name),
                                subtitle: Text('${p.type} – ${p.description}'),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}