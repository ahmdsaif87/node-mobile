import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'api_service.dart';

class GeocodeService {
  static Future<String?> reverseGeocode(double lat, double lng) async {
    // Try mobile geocoding first
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) return _formatPlacemark(placemarks.first, lat, lng);
    } on MissingPluginException {
      return _proxyReverse(lat, lng);
    } catch (_) {}

    // Fallback: Laravel proxy
    return _proxyReverse(lat, lng);
  }

  static String _formatPlacemark(Placemark p, double lat, double lng) {
    final parts = <String>[];
    if (p.street != null && p.street!.isNotEmpty) parts.add(p.street!);
    if (p.subLocality != null && p.subLocality!.isNotEmpty) parts.add(p.subLocality!);
    if (p.locality != null && p.locality!.isNotEmpty) parts.add(p.locality!);
    if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty) parts.add(p.administrativeArea!);
    if (p.country != null && p.country!.isNotEmpty) parts.add(p.country!);
    return parts.isNotEmpty ? parts.join(', ') : '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  static Future<String?> _proxyReverse(double lat, double lng) async {
    try {
      final response = await ApiService.get('/geocode/reverse?lat=$lat&lng=$lng');
      return response['address'];
    } catch (_) {}
    return null;
  }
}
