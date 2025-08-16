import 'package:url_launcher/url_launcher.dart';
import '../../models/stop.dart';

Future<void> openInGoogleMaps(List<Stop> stops) async {
  if (stops.isEmpty) return;
  final origin = '${stops.first.lat},${stops.first.lng}';
  final destination = '${stops.last.lat},${stops.last.lng}';
  final waypoints = stops.length > 2
      ? stops.sublist(1, stops.length - 1).map((s) => '${s.lat},${s.lng}').join('|')
      : '';
  final wpParam = waypoints.isNotEmpty ? '&waypoints=$waypoints' : '';

  final url = 'https://www.google.com/maps/dir/?api=1'
      '&origin=$origin&destination=$destination$wpParam&travelmode=driving';

  final uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch Google Maps');
  }
}