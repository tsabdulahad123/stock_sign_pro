import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single scanned or manually entered inventory audit row.
class AuditItem {
  final String id;
  final String uid;
  String name;
  final String sku;
  final String time;
  final String scannedAt;
  int qty;
  bool isSynced;

  AuditItem({
    required this.id,
    this.uid = '',
    required this.name,
    required this.sku,
    required this.time,
    String? scannedAt,
    this.qty = 1,
    this.isSynced = false,
  }) : scannedAt = scannedAt ?? DateTime.now().toUtc().toIso8601String();

  AuditItem copyWith({
    String? id,
    String? uid,
    String? name,
    String? sku,
    String? time,
    String? scannedAt,
    int? qty,
    bool? isSynced,
  }) {
    return AuditItem(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      time: time ?? this.time,
      scannedAt: scannedAt ?? this.scannedAt,
      qty: qty ?? this.qty,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'uid': uid,
        'name': name,
        'sku': sku,
        'time': time,
        'scannedAt': scannedAt,
        'qty': qty,
        'isSynced': isSynced,
      };

  factory AuditItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final idTimestamp = int.tryParse(id);
    final legacyTimestamp = idTimestamp == null
        ? DateTime.now().toUtc().toIso8601String()
        : DateTime.fromMicrosecondsSinceEpoch(idTimestamp)
            .toUtc()
            .toIso8601String();

    return AuditItem(
      id: id,
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown item',
      sku: json['sku'] as String? ?? '',
      time: json['time'] as String? ?? '',
      scannedAt: json['scannedAt'] as String? ?? legacyTimestamp,
      qty: (json['qty'] as int?) ?? 1,
      isSynced: (json['isSynced'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toFirestore(String ownerUid) => {
        'id': id,
        'uid': ownerUid,
        'name': name,
        'sku': sku,
        'time': time,
        'scannedAt': scannedAt,
        'qty': qty,
        'syncedAt': FieldValue.serverTimestamp(),
      };

  factory AuditItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AuditItem(
      id: data['id'] as String? ?? doc.id,
      uid: data['uid'] as String? ?? '',
      name: data['name'] as String? ?? 'Unknown item',
      sku: data['sku'] as String? ?? '',
      time: data['time'] as String? ?? '',
      scannedAt:
          data['scannedAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
      qty: (data['qty'] as num?)?.toInt() ?? 1,
      isSynced: true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
