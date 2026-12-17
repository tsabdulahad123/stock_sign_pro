import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_profile.dart';
import '../services/firebase_auth_service.dart';
import '../services/local_storage_service.dart';
import '../views/auth/login_view.dart';
import '../views/auth/verify_email_view.dart';
import '../views/dashboard/home_view.dart';
import 'audit_controller.dart';

/// GetX controller managing authentication state, validation,
/// Firebase Auth actions, and local session persistence.
class AuthController extends GetxController {
  final FirebaseAuthService _authService;
  final LocalStorageService _storage;

  AuthController({
    required FirebaseAuthService authService,
    required LocalStorageService storage,
  })  : _authService = authService,
        _storage = storage;

  final Rxn<UserProfile> currentUser = Rxn<UserProfile>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString infoMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _restoreLocalSession();
  }

  void _restoreLocalSession() {
    final cached = _storage.getUserProfile();
    if (cached != null) {
      currentUser.value = cached;
      return;
    }

    // Fallback: if Firebase still holds an active native session
    final fbUser = _authService.currentFirebaseUser;
    if (fbUser != null) {
      currentUser.value = UserProfile(
        uid: fbUser.uid,
        fullName: fbUser.displayName?.trim().isNotEmpty == true
            ? fbUser.displayName!.trim()
            : (fbUser.email ?? 'User').split('@').first,
        email: fbUser.email ?? '',
        emailVerified: fbUser.emailVerified,
        createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
      );
    }
  }

  /// Determines the initial route on app startup based on persisted session.
  Widget get initialScreen {
    final user = currentUser.value;
    if (user == null) return const LoginView();
    if (!user.emailVerified) return const VerifyEmailView();
    return const HomeView();
  }

  void clearMessages() {
    errorMessage.value = '';
    infoMessage.value = '';
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    clearMessages();

    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    if (trimmedName.length < 2) {
      errorMessage.value = 'Please enter your full name.';
      return;
    }
    if (!GetUtils.isEmail(trimmedEmail)) {
      errorMessage.value = 'Please enter a valid email address.';
      return;
    }
    if (password.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters.';
      return;
    }
    if (password != confirmPassword) {
      errorMessage.value = 'Passwords do not match.';
      return;
    }

    isLoading.value = true;
    try {
      final profile = await _authService.register(
        fullName: trimmedName,
        email: trimmedEmail,
        password: password,
      );
      currentUser.value = profile;
      await _storage.saveUserProfile(profile);
      Get.find<AuditController>().loadForUser(profile.uid);

      Get.offAll(() => const VerifyEmailView());
      Get.snackbar(
        'Verification Sent',
        'A verification email was sent to ${profile.email}.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = _authService.mapError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    clearMessages();

    final trimmedEmail = email.trim();
    if (!GetUtils.isEmail(trimmedEmail)) {
      errorMessage.value = 'Please enter a valid email address.';
      return;
    }
    if (password.isEmpty) {
      errorMessage.value = 'Password is required.';
      return;
    }

    isLoading.value = true;
    try {
      final profile = await _authService.login(
        email: trimmedEmail,
        password: password,
      );
      currentUser.value = profile;
      await _storage.saveUserProfile(profile);

      final auditController = Get.find<AuditController>();
      auditController.loadForUser(profile.uid);

      if (!profile.emailVerified) {
        Get.offAll(() => const VerifyEmailView());
        return;
      }

      // Sync down existing cloud items if local list is empty
      await auditController.pullFromCloudIfEmpty();
      Get.offAll(() => const HomeView());
    } catch (e) {
      errorMessage.value = _authService.mapError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendVerificationEmail() async {
    clearMessages();
    isLoading.value = true;
    try {
      await _authService.sendVerificationEmail();
      infoMessage.value = 'Verification email sent. Check your inbox or spam folder.';
    } catch (e) {
      errorMessage.value = _authService.mapError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkEmailVerified() async {
    clearMessages();
    isLoading.value = true;
    try {
      final verified = await _authService.reloadAndCheckEmailVerified();
      if (!verified) {
        errorMessage.value =
            'Email not verified yet. Open the link in your email, then tap again.';
        return;
      }

      final existing = currentUser.value;
      if (existing != null) {
        final updated = existing.copyWith(emailVerified: true);
        currentUser.value = updated;
        await _storage.saveUserProfile(updated);
        Get.find<AuditController>().loadForUser(updated.uid);
      }

      Get.offAll(() => const HomeView());
    } catch (e) {
      errorMessage.value = _authService.mapError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> skipEmailVerificationForDev() async {
    clearMessages();
    final existing = currentUser.value;
    if (existing != null) {
      final updated = existing.copyWith(emailVerified: true);
      currentUser.value = updated;
      await _storage.saveUserProfile(updated);
      try {
        await _authService.reloadAndCheckEmailVerified();
      } catch (_) {}
      Get.find<AuditController>().loadForUser(updated.uid);
      Get.offAll(() => const HomeView());
    } else {
      Get.offAll(() => const HomeView());
    }
  }

  Future<void> sendPasswordReset(String email) async {
    clearMessages();
    final trimmedEmail = email.trim();
    if (!GetUtils.isEmail(trimmedEmail)) {
      errorMessage.value = 'Please enter a valid email address.';
      return;
    }

    isLoading.value = true;
    try {
      await _authService.sendPasswordResetEmail(trimmedEmail);
      infoMessage.value =
          'Password reset link sent to $trimmedEmail. Check your inbox.';
    } catch (e) {
      errorMessage.value = _authService.mapError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    clearMessages();
    isLoading.value = true;
    try {
      await _authService.signOut();
    } catch (_) {
      // Always allow clearing the local session even if offline
    } finally {
      await _storage.clearSession();
      Get.find<AuditController>().clearOnLogout();
      currentUser.value = null;
      isLoading.value = false;
      Get.offAll(() => const LoginView());
    }
  }
}
