import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/models/audit_log_model.dart';

void main() {
  group('AuditLogModel.fromJson', () {
    test('memetakan seluruh field respons GET /audit-log terbaru', () {
      final log = AuditLogModel.fromJson({
        'id': 102,
        'timestamp': '2026-12-07T03:15:00+00:00',
        'event_type': 'DATA_INSERT',
        'action': 'create',
        'object_table': 'domba',
        'object_id': 501,
        'result': 'success',
        'status_code': 201,
        'actor_user_id': 1,
        'actor': {
          'id': 1,
          'nama': 'Admin Utama',
          'email': 'admin@smartbreeding.test',
        },
        'route': 'api/v1/domba',
        'method': 'POST',
        'ip_address': '127.0.0.1',
        'request_id': 'req-123',
        'detail': {
          'changed_fields': ['tag_id', 'nama'],
        },
      });

      expect(log.id, 102);
      expect(log.timestamp, '2026-12-07T03:15:00+00:00');
      expect(log.createdAt, '2026-12-07T03:15:00+00:00');
      expect(log.eventType, 'DATA_INSERT');
      expect(log.action, 'create');
      expect(log.objectTable, 'domba');
      expect(log.objectId, 501);
      expect(log.result, 'success');
      expect(log.statusCode, 201);
      expect(log.actorUserId, 1);
      expect(log.actorName, 'Admin Utama');
      expect(log.actorEmail, 'admin@smartbreeding.test');
      expect(log.route, 'api/v1/domba');
      expect(log.method, 'POST');
      expect(log.ipAddress, '127.0.0.1');
      expect(log.requestId, 'req-123');
      expect(log.detail, {
        'changed_fields': ['tag_id', 'nama'],
      });
      expect(log.formattedTimestampWib(), '2026-12-07 10:15 WIB');
    });

    test('menangani actor null untuk aksi sistem atau login gagal', () {
      final log = AuditLogModel.fromJson({
        'id': 103,
        'timestamp': '2026-12-07T16:45:00+00:00',
        'event_type': 'AUTH_FAILED',
        'action': 'login',
        'object_table': null,
        'object_id': null,
        'result': 'denied',
        'status_code': 403,
        'actor_user_id': null,
        'actor': null,
        'route': 'api/v1/auth/login',
        'method': 'POST',
        'ip_address': '10.0.2.2',
        'request_id': null,
        'detail': {'reason': 'Akun dinonaktifkan'},
      });

      expect(log.actorUserId, isNull);
      expect(log.actorName, isNull);
      expect(log.actorEmail, isNull);
      expect(log.result, 'denied');
      expect(log.statusCode, 403);
      expect(log.requestId, isNull);
      expect(log.formattedTimestampWib(), '2026-12-07 23:45 WIB');
    });
  });
}
