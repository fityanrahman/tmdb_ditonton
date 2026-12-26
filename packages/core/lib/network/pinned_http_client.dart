import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

http.Client createPinnedHttpClient({required List<int> certificateBytes}) {
  final securityContext = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(certificateBytes);
  final httpClient = HttpClient(context: securityContext);

  return IOClient(httpClient);
}
