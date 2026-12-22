import 'package:url_launcher/url_launcher.dart';

/// MGARH never embeds Google Maps or any paid maps SDK. Direction requests are
/// handed to the user's installed app or browser through a normal HTTPS link.
class MapLauncher {
  const MapLauncher();

  /// Builds a properly encoded external Google Maps search URL.
  ///
  /// Example: `https://www.google.com/maps/search/?api=1&query=26.9124,75.7873`
  static String buildSearchUrl({
    required double latitude,
    required double longitude,
    String? label,
  }) {
    final query = '$latitude,$longitude';
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    }).toString();
  }

  static String buildTextSearchUrl(String address) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address.trim(),
    }).toString();
  }

  /// Opens the URL externally. Returns `true` when the platform accepted it.
  Future<bool> open({
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    final String url;
    if (latitude != null && longitude != null) {
      url = buildSearchUrl(latitude: latitude, longitude: longitude);
    } else if (address != null && address.trim().isNotEmpty) {
      url = buildTextSearchUrl(address);
    } else {
      return false;
    }
    final uri = Uri.parse(url);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
