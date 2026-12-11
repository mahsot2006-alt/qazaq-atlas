import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/atlas_reference.dart';

void main() {
  test('Bibliographic reference round-trips through typed JSON', () {
    const item = AtlasReference('Тарихи карта', atlasMapDoi);
    final decoded = AtlasReference.fromJson(item.toJson());
    expect(decoded.title, item.title);
    expect(decoded.doi, item.doi);
  });
  test('Rejects malformed publication data', () {
    expect(
      () => AtlasReference.fromJson({'title': [], 'DOI': atlasMapDoi}),
      throwsFormatException,
    );
  });
  test('Reads Crossref-shaped JSON through an actual HTTP GET', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      expect(request.method, 'GET');
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        '{"message":{"title":["Атлас"],"DOI":"10.1234/test"}}',
      );
      request.response.close();
    });
    final item = await fetchAtlasReference(
      '10.1234/test',
      endpoint: Uri.parse('http://127.0.0.1:${server.port}/works/test'),
    );
    expect(item.title, 'Атлас');
  });
}
