import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MapsDeepLink extends StatelessWidget {
  const MapsDeepLink({super.key});




  Future<void> openMapsSearch(String query) async {
    final appUrl = Uri.parse('comgooglemaps://?q=${Uri.encodeComponent(query)}');
    final webUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}');

    if (await canLaunchUrl(appUrl)) {
      await launchUrl(appUrl, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    }
  }


  Future<void> openDirectionsToAddress(String address, {String travelMode = 'transit'}) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
          '&destination=${Uri.encodeComponent(address)}'
          '&travelmode=$travelMode'
          '&dir_action=navigate',
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }


  /*Future<void> _openDirectionsToQuery(String query, {String travelMode = 'transit'}) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
          '&destination=${Uri.encodeComponent(query)}'
          '&travelmode=$travelMode'
          '&dir_action=navigate',
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  USING THE NEXT FUN IN THE NEXT RELEASES

  Future<void> _openDirectionsToCoor(double lat, double lng, {String travelMode = 'transit'}) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
          '&destination=$lat,$lng'
          '&travelmode=$travelMode'
          '&dir_action=navigate',
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }*/


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Google Maps Deep Links')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Nearest metro station'),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => openMapsSearch("Métro d'Alger station"),
            child: const Text('Search: nearest metro stations'),
          ),



          const SizedBox(height: 24),
          const Text('Directions to specific coordinates.'),
          const SizedBox(height: 8),

          const Text('Directions to an address string.'),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => openDirectionsToAddress("Place des Martyrs, Alger", travelMode: 'driving'),
            child: const Text('Navigate to address (driving)'),
          ),
        ],
      ),
    );
  }
}
