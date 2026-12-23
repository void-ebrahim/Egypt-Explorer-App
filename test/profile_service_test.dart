import 'dart:convert';
import 'dart:io';

import 'package:egypt_explorer/services/profile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late ProfileService service;
  bool deleted = false;
  final requests = <String>[];

  setUp(() async {
    deleted = false;
    requests.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add('${request.method} ${request.uri.path}');
      if (request.uri.path == '/rest/v1/notifications' &&
          request.method == 'DELETE') {
        deleted = true;
        request.response.statusCode = HttpStatus.noContent;
      } else if (request.uri.path == '/rest/v1/notifications' &&
          request.method == 'GET') {
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(deleted
            ? []
            : [
                {
                  'id': 42,
                  'title': 'Trip saved',
                  'body': 'Your trip is ready.',
                  'is_read': false,
                  'created_at': '2026-04-15T10:00:00Z',
                }
              ]));
      } else {
        request.response.statusCode = HttpStatus.notFound;
        request.response.write('{"message":"Unexpected request"}');
      }
      await request.response.close();
    });
    client = SupabaseClient(
        'http://${server.address.address}:${server.port}', 'local-test-key');
    service = ProfileService(client: client);
  });

  tearDown(() async {
    await server.close(force: true);
    await client.dispose();
  });

  test('deleting a notification refreshes the unread indicator', () async {
    final notifications = await service.fetchNotifications();
    expect(notifications, hasLength(1));
    expect(service.hasUnread.value, isTrue);

    await service.deleteNotification(42);

    expect(requests, [
      'GET /rest/v1/notifications',
      'DELETE /rest/v1/notifications',
      'GET /rest/v1/notifications',
    ]);
    expect(service.hasUnread.value, isFalse);
  });
}
