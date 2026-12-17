import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_profile.dart';

/// Handles Firebase Authentication (registration, email verification,
/// email/password sign-in, password reset, and logout) and user profile sync.
class FirebaseAuthService {
  bool get _isFirebaseInitialized => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth {
    if (!_isFirebaseInitialized) {
      throw FirebaseAuthException(
        code: 'firebase-not-initialized',
        message: 'Firebase is not initialized.',
      );
    }
    return FirebaseAuth.instance;
  }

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

  User? get currentFirebaseUser {
    if (!_isFirebaseInitialized) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-creation-failed',
        message: 'Unable to create user account.',
      );
    }

    await user.updateDisplayName(fullName.trim());
    await user.sendEmailVerification();
    await user.reload();

    final profile = UserProfile(
      uid: user.uid,
      fullName: fullName.trim(),
      email: user.email ?? email.trim(),
      emailVerified: user.emailVerified,
      createdAt: DateTime.now().toUtc(),
    );

    // Best-effort Firestore profile write so network hiccups don't undo registration
    try {
      await _usersRef.doc(user.uid).set(profile.toFirestore(isCreate: true));
    } catch (_) {}

    return profile;
  }

  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'login-failed',
        message: 'Unable to sign in.',
      );
    }

    await user.reload();
    final freshUser = _auth.currentUser ?? user;

    String fullName = freshUser.displayName?.trim() ?? '';
    DateTime createdAt = freshUser.metadata.creationTime ?? DateTime.now().toUtc();

    try {
      final doc = await _usersRef.doc(freshUser.uid).get();
      if (doc.exists) {
        final cloudProfile = UserProfile.fromFirestore(doc);
        if (cloudProfile.fullName.isNotEmpty) {
          fullName = cloudProfile.fullName;
        }
        createdAt = cloudProfile.createdAt;
        if (freshUser.emailVerified && !cloudProfile.emailVerified) {
          await _usersRef.doc(freshUser.uid).update({
            'emailVerified': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } else {
        final newProfile = UserProfile(
          uid: freshUser.uid,
          fullName: fullName.isEmpty ? 'Stocksyn User' : fullName,
          email: freshUser.email ?? email.trim(),
          emailVerified: freshUser.emailVerified,
          createdAt: createdAt,
        );
        await _usersRef.doc(freshUser.uid).set(newProfile.toFirestore(isCreate: true));
      }
    } catch (_) {}

    if (fullName.isEmpty) {
      fullName = (freshUser.email ?? email).split('@').first;
    }

    return UserProfile(
      uid: freshUser.uid,
      fullName: fullName,
      email: freshUser.email ?? email.trim(),
      emailVerified: freshUser.emailVerified,
      createdAt: createdAt,
    );
  }

  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No signed-in user found. Please log in again.',
      );
    }
    await user.sendEmailVerification();
  }

  Future<bool> reloadAndCheckEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final refreshed = _auth.currentUser;
    final verified = refreshed?.emailVerified ?? false;
    if (verified && refreshed != null) {
      try {
        final docRef = _usersRef.doc(refreshed.uid);
        final doc = await docRef.get();
        if (doc.exists) {
          await docRef.update({
            'emailVerified': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          final fallbackName = refreshed.displayName?.trim().isNotEmpty == true
              ? refreshed.displayName!.trim()
              : (refreshed.email ?? 'User').split('@').first;
          final profile = UserProfile(
            uid: refreshed.uid,
            fullName: fallbackName,
            email: refreshed.email ?? '',
            emailVerified: true,
            createdAt: DateTime.now().toUtc(),
          );
          await docRef.set(profile.toFirestore(isCreate: true));
        }
      } catch (_) {}
    }
    return verified;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    if (!_isFirebaseInitialized) return;
    await _auth.signOut();
  }

  String mapError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
          return 'No account found with this email address.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'Network error. Check your internet connection.';
        case 'operation-not-allowed':
          return 'Email/Password sign-in is not enabled in Firebase.';
        case 'firebase-not-initialized':
          return 'Firebase is not initialized on this platform.';
        default:
          return error.message ?? 'Authentication error (${error.code}).';
      }
    }
    return error.toString();
  }
}
