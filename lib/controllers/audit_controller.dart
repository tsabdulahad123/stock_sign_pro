import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../models/audit_item.dart';
import '../services/firestore_sync_service.dart';
import '../services/local_storage_service.dart';

class SyncResult {
  final int done;
  final int failed;
  final String? error;
  const SyncResult(this.done, this.failed, [this.error]);
}

/// GetX controller managing offline-first inventory scans, search/filtering,
/// network connectivity, and Cloud Firestore synchronization.
class AuditController extends GetxController {
  final LocalStorageService _storage;
  final FirestoreSyncService _syncService;

  AuditController({
    required LocalStorageService storage,
    required FirestoreSyncService syncService,
  })  : _storage = storage,
        _syncService = syncService;

  final RxList<AuditItem> items = <AuditItem>[].obs;
  final RxBool isOnline = true.obs;
  final RxBool isSyncing = false.obs;
  final RxBool autoSync = false.obs;
  final RxDouble syncProgress = 0.0.obs;
  final RxInt syncDone = 0.obs;
  final RxInt syncFailed = 0.obs;
  final RxInt syncTotal = 0.obs;

  final RxString searchText = ''.obs;
  final RxString filter = 'All'.obs; // All | Pending | Synced

  String _activeUid = '';
  Timer? _autoTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  int get totalScans => items.length;
  int get pendingCount => items.where((i) => !i.isSynced).length;
  int get syncedCount => items.where((i) => i.isSynced).length;

  List<AuditItem> get visibleItems {
    final query = searchText.value.trim().toLowerCase();
    return items.where((item) {
      if (filter.value == 'Pending' && item.isSynced) return false;
      if (filter.value == 'Synced' && !item.isSynced) return false;
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.sku.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    autoSync.value = _storage.getAutoSync();
    final cachedUser = _storage.getUserProfile();
    if (cachedUser != null) {
      loadForUser(cachedUser.uid);
    }
    _initConnectivity();
    _autoTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _autoSyncIfEnabled(),
    );
  }

  Future<void> _initConnectivity() async {
    final connectivity = Connectivity();
    try {
      isOnline.value = _hasConnection(await connectivity.checkConnectivity());
    } catch (_) {
      isOnline.value = false;
    }

    _connectivitySubscription = connectivity.onConnectivityChanged.listen(
      (results) {
        final online = _hasConnection(results);
        final cameOnline = online && !isOnline.value;
        isOnline.value = online;
        if (cameOnline) _autoSyncIfEnabled();
      },
      onError: (_) => isOnline.value = false,
    );
  }

  bool _hasConnection(List<ConnectivityResult> r) =>
      r.any((e) => e != ConnectivityResult.none);

  void _autoSyncIfEnabled() {
    if (_activeUid.isNotEmpty &&
        autoSync.value &&
        isOnline.value &&
        !isSyncing.value &&
        pendingCount > 0) {
      unawaited(syncNow());
    }
  }

  void loadForUser(String uid) {
    _activeUid = uid;
    items.assignAll(_storage.loadAuditItems(uid));
    syncProgress.value = 0.0;
    syncDone.value = 0;
    syncFailed.value = 0;
    syncTotal.value = 0;
  }

  void clearOnLogout() {
    _activeUid = '';
    items.clear();
    searchText.value = '';
    filter.value = 'All';
    syncProgress.value = 0.0;
    syncDone.value = 0;
    syncFailed.value = 0;
    syncTotal.value = 0;
  }

  Future<void> _persistItems() async {
    if (_activeUid.isNotEmpty) {
      await _storage.saveAuditItems(_activeUid, items.toList());
    }
  }

  String _timeNow([DateTime? dateTime]) {
    final now = dateTime ?? DateTime.now();
    int hour = now.hour % 12;
    if (hour == 0) hour = 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Future<void> addScan(String sku, {String? name, int qty = 1}) async {
    final normalizedSku = sku.trim();
    if (normalizedSku.isEmpty) return;

    final cleanName = name?.trim();
    final existingIndex =
        items.indexWhere((i) => !i.isSynced && i.sku == normalizedSku);
    if (existingIndex != -1) {
      final existing = items[existingIndex];
      existing.qty += qty;
      if (cleanName != null && cleanName.isNotEmpty) {
        existing.name = cleanName;
      }
      items.refresh();
      await _persistItems();
      return;
    }

    final now = DateTime.now();
    items.insert(
      0,
      AuditItem(
        id: now.microsecondsSinceEpoch.toString(),
        uid: _activeUid,
        name: (cleanName != null && cleanName.isNotEmpty)
            ? cleanName
            : 'SKU $normalizedSku',
        sku: normalizedSku,
        time: _timeNow(now),
        scannedAt: now.toUtc().toIso8601String(),
        qty: qty < 1 ? 1 : qty,
      ),
    );
    await _persistItems();
  }

  Future<void> updateItem(AuditItem item, {String? name, int? qty}) async {
    if (name != null && name.trim().isNotEmpty) {
      item.name = name.trim();
    }
    if (qty != null) {
      if (qty <= 0) {
        await deleteItem(item);
        return;
      }
      item.qty = qty;
    }
    item.isSynced = false;
    items.refresh();
    await _persistItems();
  }

  Future<void> deleteItem(AuditItem item) async {
    items.remove(item);
    await _persistItems();
    if (item.isSynced && _activeUid.isNotEmpty && isOnline.value) {
      try {
        await _syncService.deleteItem(_activeUid, item.id);
      } catch (_) {}
    }
  }

  Future<void> clearSynced() async {
    items.removeWhere((i) => i.isSynced);
    await _persistItems();
  }

  Future<void> toggleAutoSync(bool value) async {
    autoSync.value = value;
    await _storage.setAutoSync(value);
    if (value) _autoSyncIfEnabled();
  }

  void cycleFilter() {
    if (filter.value == 'All') {
      filter.value = 'Pending';
    } else if (filter.value == 'Pending') {
      filter.value = 'Synced';
    } else {
      filter.value = 'All';
    }
  }

  Future<SyncResult> syncNow() async {
    if (_activeUid.isEmpty) {
      return const SyncResult(0, 0, 'User session not found.');
    }
    if (isSyncing.value) {
      return const SyncResult(0, 0, 'Sync already running.');
    }
    final pending = items.where((i) => !i.isSynced).toList();
    if (pending.isEmpty) return const SyncResult(0, 0);
    if (!isOnline.value) {
      return SyncResult(0, pending.length, 'No internet connection detected.');
    }

    isSyncing.value = true;
    syncDone.value = 0;
    syncFailed.value = 0;
    syncTotal.value = pending.length;
    syncProgress.value = 0.0;

    int done = 0;
    int failed = 0;
    String? error;

    try {
      for (final item in pending) {
        try {
          await _syncService.uploadItem(_activeUid, item);
          item.isSynced = true;
          await _persistItems();
          done++;
          syncDone.value = done;
        } catch (e) {
          failed++;
          syncFailed.value = failed;
          error ??= e.toString();
        }
        items.refresh();
        syncProgress.value = (done + failed) / syncTotal.value;
      }
    } finally {
      isSyncing.value = false;
    }

    return SyncResult(done, failed, error);
  }

  Future<void> pullFromCloudIfEmpty() async {
    if (items.isNotEmpty || _activeUid.isEmpty || !isOnline.value) return;
    await pullFromCloud();
  }

  Future<int> pullFromCloud() async {
    if (_activeUid.isEmpty || !isOnline.value) return 0;
    final cloudItems = await _syncService.fetchItems(_activeUid);
    if (cloudItems.isEmpty) return 0;

    final existingIds = items.map((e) => e.id).toSet();
    int added = 0;
    for (final cloud in cloudItems) {
      if (!existingIds.contains(cloud.id)) {
        items.add(cloud);
        added++;
      }
    }
    if (added > 0) {
      items.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
      await _persistItems();
    }
    return added;
  }

  @override
  void onClose() {
    _autoTimer?.cancel();
    _connectivitySubscription?.cancel();
    super.onClose();
  }
}
