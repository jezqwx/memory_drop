import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PlaceSearchResult {
  const PlaceSearchResult({required this.name, required this.position});

  final String name;
  final LatLng position;
}

abstract class PlaceSearchService {
  Future<List<PlaceSearchResult>> search(String query, String languageCode);
}

/// Public Nominatim permits user-triggered search, but forbids autocomplete.
/// A production service with many users should use its own proxy and cache.
class NominatimPlaceSearchService implements PlaceSearchService {
  NominatimPlaceSearchService(this._client);

  final http.Client _client;
  final _cache = <String, List<PlaceSearchResult>>{};
  DateTime? _lastRequest;

  @override
  Future<List<PlaceSearchResult>> search(
    String query,
    String languageCode,
  ) async {
    final key = '$languageCode:${query.trim().toLowerCase()}';
    if (_cache.containsKey(key)) return _cache[key]!;
    final lastRequest = _lastRequest;
    if (lastRequest != null) {
      final wait =
          const Duration(seconds: 1) - DateTime.now().difference(lastRequest);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    _lastRequest = DateTime.now();
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': query.trim(),
      'format': 'jsonv2',
      'limit': '5',
      'accept-language': languageCode,
    });
    final response = await _client
        .get(
          uri,
          headers: {
            'User-Agent': 'MemoryDrop/1.0 (com.example.memory_drop)',
            'Accept-Language': languageCode,
          },
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw const FormatException('Search failed');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    final results = <PlaceSearchResult>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final lat = double.tryParse(item['lat']?.toString() ?? '');
      final lon = double.tryParse(item['lon']?.toString() ?? '');
      final name = item['display_name']?.toString();
      if (lat == null || lon == null || name == null) {
        continue;
      }
      results.add(PlaceSearchResult(name: name, position: LatLng(lat, lon)));
    }
    _cache[key] = results;
    return results;
  }
}

final placeSearchServiceProvider = Provider<PlaceSearchService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return NominatimPlaceSearchService(client);
});
