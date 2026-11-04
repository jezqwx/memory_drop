import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:memory_drop/presentation/services/place_search_service.dart';

void main() {
  test(
    'Search sends a user-triggered Nominatim request and caches results',
    () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.url.queryParameters['q'], 'Almaty');
        expect(request.url.queryParameters['limit'], '5');
        expect(request.headers['User-Agent'], contains('MemoryDrop'));
        return http.Response(
          '[{"display_name":"Almaty, Kazakhstan","lat":"43.2389","lon":"76.8897"}]',
          200,
        );
      });
      final service = NominatimPlaceSearchService(client);
      final first = await service.search('Almaty', 'en');
      final second = await service.search(' Almaty ', 'en');
      expect(first.single.name, 'Almaty, Kazakhstan');
      expect(second.single.position.latitude, closeTo(43.2389, 0.00001));
      expect(calls, 1);
      client.close();
    },
  );
}
