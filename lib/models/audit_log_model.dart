/// Model entri log aktivitas sesuai kontrak `GET /audit-log`.
class AuditLogModel {
  final int id;
  final String? timestamp;
  final String? eventType;
  final String action;
  final String? objectTable;
  final dynamic objectId;
  final String? result;
  final int? statusCode;
  final int? actorUserId;
  final String? actorName;
  final String? actorEmail;
  final String? route;
  final String? method;
  final String? ipAddress;
  final String? requestId;
  final Map<String, dynamic>? detail;

  AuditLogModel({
    required this.id,
    this.timestamp,
    this.eventType,
    required this.action,
    this.objectTable,
    this.objectId,
    this.result,
    this.statusCode,
    this.actorUserId,
    this.actorName,
    this.actorEmail,
    this.route,
    this.method,
    this.ipAddress,
    this.requestId,
    this.detail,
  });

  String? get createdAt => timestamp;
  Map<String, dynamic>? get metadata => detail;

  /// Memformat [timestamp] ISO 8601 ke zona WIB (`UTC+7`) yang mudah dibaca.
  String formattedTimestampWib() {
    if (timestamp == null || timestamp!.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(timestamp!);
    if (parsed == null) return timestamp!;
    final wib = parsed.toUtc().add(const Duration(hours: 7));
    String p2(int n) => n.toString().padLeft(2, '0');
    return '${wib.year}-${p2(wib.month)}-${p2(wib.day)} '
        '${p2(wib.hour)}:${p2(wib.minute)} WIB';
  }

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    String? actorName;
    String? actorEmail;
    if (json['actor'] is Map) {
      final actor = json['actor'] as Map;
      actorName = (actor['nama'] ?? actor['name'])?.toString();
      actorEmail = actor['email']?.toString();
      actorName ??= actorEmail;
    } else if (json['actor_nama'] != null || json['actor_name'] != null) {
      actorName = (json['actor_nama'] ?? json['actor_name']).toString();
    }

    Map<String, dynamic>? detailMap;
    final rawDetail =
        json['detail'] ?? json['metadata'] ?? json['changes'] ?? json['payload'];
    if (rawDetail is Map) {
      detailMap = Map<String, dynamic>.from(rawDetail);
    }

    int? parseNullableInt(dynamic raw) {
      if (raw == null) return null;
      if (raw is int) return raw;
      return int.tryParse(raw.toString());
    }

    return AuditLogModel(
      id: parseNullableInt(json['id']) ?? 0,
      timestamp: (json['timestamp'] ?? json['created_at'])?.toString(),
      eventType: json['event_type']?.toString(),
      action: (json['action'] ?? '-').toString(),
      objectTable: json['object_table']?.toString(),
      objectId: json['object_id'],
      result: json['result']?.toString(),
      statusCode: parseNullableInt(json['status_code']),
      actorUserId: parseNullableInt(json['actor_user_id']),
      actorName: actorName,
      actorEmail: actorEmail,
      route: json['route']?.toString(),
      method: json['method']?.toString(),
      ipAddress: json['ip_address']?.toString(),
      requestId: json['request_id']?.toString(),
      detail: detailMap,
    );
  }
}
