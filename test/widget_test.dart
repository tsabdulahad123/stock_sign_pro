import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncable_audit/controllers/audit_controller.dart';
import 'package:syncable_audit/controllers/auth_controller.dart';
import 'package:syncable_audit/models/audit_item.dart';
import 'package:syncable_audit/models/user_profile.dart';
import 'package:syncable_audit/services/firebase_auth_service.dart';
import 'package:syncable_audit/services/firestore_sync_service.dart';
import 'package:syncable_audit/services/local_storage_service.dart';
import 'package:syncable_audit/views/auth/forgot_password_view.dart';
import 'package:syncable_audit/views/auth/login_view.dart';
import 'package:syncable_audit/views/auth/register_view.dart';
import 'package:syncable_audit/widgets/app_logo.dart';

class FakeFirebaseAuthService implements FirebaseAuthService {
  bool signedOutCalled = false;
  String? resetSentTo;
  UserProfile? registeredProfile;
  UserProfile? loginProfile;
  bool verifiedResult = true;

  @override
  get currentFirebaseUser => null;

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    registeredProfile = UserProfile(
      uid: 'uid-123',
      fullName: fullName,
      email: email,
      emailVerified: false,
      createdAt: DateTime.utc(2026, 1, 1),
    );
    return registeredProfile!;
  }

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    return loginProfile ??
        UserProfile(
          uid: 'uid-123',
          fullName: 'Test User',
          email: email,
          emailVerified: true,
          createdAt: DateTime.utc(2026, 1, 1),
        );
  }

  @override
  Future<void> sendVerificationEmail() async {}

  @override
  Future<bool> reloadAndCheckEmailVerified() async => verifiedResult;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetSentTo = email;
  }

  @override
  Future<void> signOut() async {
    signedOutCalled = true;
  }

  @override
  String mapError(Object error) => error.toString();
}

class FakeFirestoreSyncService implements FirestoreSyncService {
  final List<AuditItem> uploaded = [];

  @override
  Future<void> uploadItem(String uid, AuditItem item) async {
    uploaded.add(item);
  }

  @override
  Future<List<AuditItem>> fetchItems(String uid) async => uploaded;

  @override
  Future<void> deleteItem(String uid, String itemId) async {
    uploaded.removeWhere((i) => i.id == itemId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorageService storage;
  late FakeFirebaseAuthService fakeAuthService;
  late FakeFirestoreSyncService fakeSyncService;
  late AuditController auditController;
  late AuthController authController;

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    storage = await LocalStorageService().init();
    fakeAuthService = FakeFirebaseAuthService();
    fakeSyncService = FakeFirestoreSyncService();

    auditController = Get.put(
      AuditController(storage: storage, syncService: fakeSyncService),
    );
    authController = Get.put(
      AuthController(authService: fakeAuthService, storage: storage),
    );
  });

  tearDown(() {
    Get.reset();
  });

  group('Model & LocalStorageService Tests', () {
    test('UserProfile JSON serialization preserves fields', () {
      final profile = UserProfile(
        uid: 'u-1',
        fullName: 'Ali Raza',
        email: 'ali@example.com',
        emailVerified: true,
        createdAt: DateTime.utc(2026, 5, 1),
      );

      final json = profile.toJson();
      final decoded = UserProfile.fromJson(json);
      expect(decoded.uid, 'u-1');
      expect(decoded.fullName, 'Ali Raza');
      expect(decoded.email, 'ali@example.com');
      expect(decoded.emailVerified, true);
    });

    test('LocalStorageService persists and clears user session', () async {
      final profile = UserProfile(
        uid: 'u-2',
        fullName: 'Sara Khan',
        email: 'sara@example.com',
        emailVerified: true,
        createdAt: DateTime.utc(2026, 5, 2),
      );
      await storage.saveUserProfile(profile);
      expect(storage.getUserProfile()?.email, 'sara@example.com');

      await storage.clearSession();
      expect(storage.getUserProfile(), isNull);
    });

    test('AuditItem JSON serialization works cleanly', () {
      final item = AuditItem(
        id: '101',
        uid: 'u-1',
        name: 'Wireless Mouse',
        sku: 'SKU-889',
        time: '12:30 PM',
        qty: 4,
        isSynced: false,
      );
      final decoded = AuditItem.fromJson(item.toJson());
      expect(decoded.id, '101');
      expect(decoded.name, 'Wireless Mouse');
      expect(decoded.sku, 'SKU-889');
      expect(decoded.qty, 4);
      expect(decoded.isSynced, false);
    });
  });

  group('AuditController Offline & Sync Tests', () {
    test('addScan saves locally and syncNow uploads to Firestore service', () async {
      auditController.loadForUser('u-1');
      auditController.isOnline.value = true;

      await auditController.addScan('123456', name: 'Notebook');
      expect(auditController.totalScans, 1);
      expect(auditController.pendingCount, 1);
      expect(auditController.items.first.name, 'Notebook');

      final result = await auditController.syncNow();
      expect(result.done, 1);
      expect(result.failed, 0);
      expect(auditController.pendingCount, 0);
      expect(auditController.syncedCount, 1);
      expect(fakeSyncService.uploaded.length, 1);
    });
  });

  group('AuthController Validation Tests', () {
    test('register validates fields before calling Firebase', () async {
      await authController.register(
        fullName: '',
        email: 'bad-email',
        password: '123',
        confirmPassword: '456',
      );
      expect(authController.errorMessage.value, isNotEmpty);

      await authController.register(
        fullName: 'Ali',
        email: 'ali@test.com',
        password: 'password123',
        confirmPassword: 'different',
      );
      expect(authController.errorMessage.value, 'Passwords do not match.');
    });

    test('sendPasswordReset validates email and calls Firebase service', () async {
      await authController.sendPasswordReset('invalid');
      expect(authController.errorMessage.value, 'Please enter a valid email address.');

      await authController.sendPasswordReset('student@comsats.edu.pk');
      expect(fakeAuthService.resetSentTo, 'student@comsats.edu.pk');
      expect(authController.infoMessage.value, contains('Password reset link sent'));
    });
  });

  group('MVC GetX Views Widget Tests', () {
    testWidgets('LoginView renders Email/Password without demo buttons', (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginView()));

      expect(find.byType(AppLogo), findsOneWidget);
      expect(find.text('LOG IN'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);
      expect(find.textContaining('Demo'), findsNothing);
    });

    testWidgets('RegisterView shows all 4 required fields', (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: RegisterView()));

      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password (min 6 characters)'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(find.text('CREATE ACCOUNT'), findsOneWidget);
    });

    testWidgets('ForgotPasswordView renders reset UI', (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: ForgotPasswordView()));

      expect(find.text('Forgot your password?'), findsOneWidget);
      expect(find.text('SEND RESET LINK'), findsOneWidget);
    });
  });
}
