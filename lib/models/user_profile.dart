import 'package:cloud_firestore/cloud_firestore.dart';

/// Authenticated user profile stored in Cloud Firestore and persisted locally
/// via SharedPreferences for offline access.
class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  final bool emailVerified;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.emailVerified,
    required this.createdAt,
  });

  UserProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    bool? emailVerified,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'emailVerified': emailVerified,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt'] as String?;
    return UserProfile(
      uid: json['uid'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
      emailVerified: json['emailVerified'] as bool? ?? false,
      createdAt:
          rawDate != null ? (DateTime.tryParse(rawDate) ?? DateTime.now()) : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore({bool isCreate = false}) {
    final data = <String, dynamic>{
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'emailVerified': emailVerified,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (isCreate) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    return data;
  }

  factory UserProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    return UserProfile(
      uid: data['uid'] as String? ?? doc.id,
      fullName: data['fullName'] as String? ?? 'User',
      email: data['email'] as String? ?? '',
      emailVerified: data['emailVerified'] as bool? ?? false,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
