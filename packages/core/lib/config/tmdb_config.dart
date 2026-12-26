class TmdbConfig {
  const TmdbConfig({
    required this.apiKey,
    this.host = 'api.themoviedb.org',
    this.basePath = '/3',
  });

  final String apiKey;
  final String host;
  final String basePath;

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    return Uri.https(host, '$basePath$path', {
      'api_key': apiKey,
      if (queryParameters != null) ...queryParameters,
    });
  }
}
