import 'dart:io';

import 'package:ditonton_core/network/pinned_http_client.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('creates a pinned client from the bundled certificate', () async {
    final certificateData = await rootBundle.load(
      'certificates/themoviedb_org.pem',
    );
    final client = createPinnedHttpClient(
      certificateBytes: certificateData.buffer.asUint8List(
        certificateData.offsetInBytes,
        certificateData.lengthInBytes,
      ),
    );

    expect(client, isA<http.Client>());
    client.close();
  });

  test('throws when certificate bytes are invalid', () {
    expect(
      () => createPinnedHttpClient(certificateBytes: [1, 2, 3]),
      throwsA(isA<TlsException>()),
    );
  });
}
