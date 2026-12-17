import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../controllers/audit_controller.dart';
import '../../controllers/auth_controller.dart';

class SyncSettingsView extends StatelessWidget {
  const SyncSettingsView({super.key});

  Future<void> _startSync(BuildContext context, AuditController audit) async {
    final result = await audit.syncNow();
    if (!context.mounted) return;
    final msg = result.error != null
        ? 'Sync error: ${result.error} (${result.failed} pending)'
        : result.done == 0
            ? 'All items are already synced'
            : 'Synced ${result.done} item(s) to Cloud Firestore';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _restoreFromCloud(
      BuildContext context, AuditController audit) async {
    if (!audit.isOnline.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No internet connection detected.')),
      );
      return;
    }
    try {
      final added = await audit.pullFromCloud();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(added > 0
              ? 'Restored $added item(s) from Cloud Firestore'
              : 'Local records are up to date with Cloud Firestore'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restore failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Get.find<AuthController>();
    final AuditController audit = Get.find<AuditController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        title: const Text('Sync & Profile'),
      ),
      body: Obx(() {
        final user = auth.currentUser.value;
        final online = audit.isOnline.value;
        final syncing = audit.isSyncing.value;
        final progress = audit.syncProgress.value;
        final percent = (progress * 100).round();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ----- Locally Persisted User Profile Card -----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.lightBlue,
                      child: Icon(Icons.person, color: AppColors.navy, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'User',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.grey),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                user?.emailVerified == true
                                    ? Icons.verified
                                    : Icons.info_outline,
                                size: 14,
                                color: user?.emailVerified == true
                                    ? AppColors.green
                                    : AppColors.orange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                user?.emailVerified == true
                                    ? 'Email Verified · Saved Offline'
                                    : 'Email Pending Verification',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: user?.emailVerified == true
                                      ? AppColors.green
                                      : AppColors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // ----- Cloud Firestore Sync Card -----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'CLOUD FIRESTORE SYNC',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          online ? 'ONLINE' : 'OFFLINE',
                          style: TextStyle(
                            fontSize: 12,
                            color: online ? AppColors.green : AppColors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Scans are saved offline first and synced directly to your Firebase Cloud Firestore account.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed:
                            syncing ? null : () => _startSync(context, audit),
                        icon: syncing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.cloud_upload_outlined),
                        label: Text(syncing ? 'SYNCING…' : 'SYNC NOW'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: syncing
                            ? null
                            : () => _restoreFromCloud(context, audit),
                        icon: const Icon(Icons.cloud_download_outlined),
                        label: const Text('RESTORE FROM CLOUD'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // ----- Auto-sync switch -----
            Card(
              child: SwitchListTile(
                title: const Text(
                  'AUTO-SYNC WHEN ONLINE',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Automatically uploads pending scans every 30s while online',
                ),
                value: audit.autoSync.value,
                activeThumbColor: AppColors.green,
                onChanged: (value) => audit.toggleAutoSync(value),
              ),
            ),
            const SizedBox(height: 10),

            // ----- Progress card -----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      syncing
                          ? 'SYNCING: ${audit.syncDone.value + audit.syncFailed.value}/${audit.syncTotal.value} PROCESSED'
                          : audit.syncTotal.value > 0
                              ? 'LAST SYNC: ${audit.syncDone.value} SUCCEEDED, ${audit.syncFailed.value} FAILED'
                              : 'PENDING: ${audit.pendingCount} ITEMS',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: AppColors.blue,
                      backgroundColor: const Color(0xFFDCE3F1),
                    ),
                    const SizedBox(height: 6),
                    Text('Progress $percent%',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            OutlinedButton.icon(
              onPressed: audit.syncedCount == 0 ? null : audit.clearSynced,
              icon: const Icon(Icons.delete_sweep),
              label: const Text('CLEAR SYNCED ITEMS'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: auth.logout,
              icon: const Icon(Icons.logout),
              label: const Text('LOG OUT'),
            ),
          ],
        );
      }),
    );
  }
}
