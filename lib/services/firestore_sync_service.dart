import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/audit_item.dart';

/// Cloud Firestore sync layer for per-user inventory audit scans.
class FirestoreSyncService {
  bool get _isFirebaseInitialized => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore {
    if (!_isFirebaseInitialized) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'firebase-not-initialized',
        message: 'Firebase is not initialized.',
      );
    }
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _itemsCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('audit_items');

  Future<void> uploadItem(String uid, AuditItem item) async {
    if (!_isFirebaseInitialized) return;
    await _itemsCollection(uid).doc(item.id).set(item.toFirestore(uid));
  }

  Future<List<AuditItem>> fetchItems(String uid) async {
    if (!_isFirebaseInitialized) return [];
    final snapshot = await _itemsCollection(uid).get();
    final items = snapshot.docs.map(AuditItem.fromFirestore).toList();
    // Sort client-side to avoid requiring composite Firestore indexes
    items.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return items;
  }

  Future<void> deleteItem(String uid, String itemId) async {
    if (!_isFirebaseInitialized) return;
    await _itemsCollection(uid).doc(itemId).delete();
  }
}
