class AuditLogModel {
  final int id;
  final int? actorUserId;
  final String? actorName;
  final String action;
  final String? objectTable;
  final dynamic objectId;
  final String? result;
  final Map<String, dynamic>? metadata;
  final String? createdAt;

  AuditLogModel({
    required this.id,
    this.actorUserId,
    this.actorName,
    required this.action,
    this.objectTable,
    this.objectId,
    this.result,
    this.metadata,
    this.createdAt,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    String? actorName;
    if (json['actor'] is Map) {
      final actor = json['actor'] as Map;
      actorName = (actor['nama'] ?? actor['name'] ?? actor['email'])?.toString();
    } else if (json['actor_nama'] != null || json['actor_name'] != null) {
      actorName = (json['actor_nama'] ?? json['actor_name']).toString();
    }

    Map<String, dynamic>? meta;
    final rawMeta = json['metadata'] ?? json['changes'] ?? json['detail'] ?? json['payload'];
    if (rawMeta is Map) {
      meta = Map<String, dynamic>.from(rawMeta);
    }

    return AuditLogModel(
      id: json['id'] is int
          ? json['id'] as int
          : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      actorUserId: json['actor_user_id'] is int
          ? json['actor_user_id'] as int
          : int.tryParse(json['actor_user_id']?.toString() ?? ''),
      actorName: actorName,
      action: (json['action'] ?? '-').toString(),
      objectTable: json['object_table']?.toString(),
      objectId: json['object_id'],
      result: json['result']?.toString(),
      metadata: meta,
      createdAt: json['created_at']?.toString(),
    );
  }
}
