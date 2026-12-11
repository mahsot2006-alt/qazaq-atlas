import 'dart:convert';
import 'dart:io';

class AtlasReference {
  const AtlasReference(this.title, this.doi);
  final String title;
  final String doi;

  factory AtlasReference.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final doi = json['DOI'];
    if (title is! List ||
        title.isEmpty ||
        title.first is! String ||
        (title.first as String).trim().isEmpty ||
        doi is! String ||
        doi.isEmpty) {
      throw const FormatException('Invalid Crossref record');
    }
    return AtlasReference(title.first as String, doi);
  }

  Map<String, dynamic> toJson() => {
    'title': [title],
    'DOI': doi,
  };
}

const atlasMapDoi = '10.1038/s41597-025-04516-9';

Future<AtlasReference> fetchAtlasReference(String doi, {Uri? endpoint}) async {
  final uri = endpoint ?? Uri.https('api.crossref.org', '/works/$doi');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    final request = await client
        .getUrl(uri)
        .timeout(const Duration(seconds: 8));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    final data = jsonDecode(
      await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8)),
    );
    if (data is! Map || data['message'] is! Map<String, dynamic>) {
      throw const FormatException('Missing Crossref message');
    }
    return AtlasReference.fromJson(data['message'] as Map<String, dynamic>);
  } finally {
    client.close(force: true);
  }
}
