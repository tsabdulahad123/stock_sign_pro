import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../controllers/audit_controller.dart';
import '../../controllers/auth_controller.dart';
import '../items/items_view.dart';
import '../scanner/scanner_view.dart';
import '../settings/sync_settings_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _confirmLogout(AuthController auth) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Sign out and clear local session on this device?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('LOG OUT'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await auth.logout();
    }
  }

  Widget _statRow(String label, int value, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              Text(
                '$value',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          CircleAvatar(
            radius: 16,
            backgroundColor: color,
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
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
        automaticallyImplyLeading: false,
        title: Obx(
          () => Text(
            auth.currentUser.value?.fullName ?? 'Stocksyn Pro',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(auth),
          ),
        ],
      ),
      body: Obx(() {
        final user = auth.currentUser.value;
        final online = audit.isOnline.value;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.navy,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      user?.email ?? '',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: online
                          ? AppColors.green.withValues(alpha: 0.2)
                          : AppColors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      online ? 'ONLINE' : 'OFFLINE',
                      style: TextStyle(
                        color: online
                            ? const Color(0xFF5BE07F)
                            : const Color(0xFFFF8A80),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _statRow('TOTAL SCANS:', audit.totalScans,
                              AppColors.navy, Icons.qr_code_scanner),
                          const Divider(height: 12),
                          _statRow('PENDING SYNC:', audit.pendingCount,
                              AppColors.orange, Icons.sync),
                          const Divider(height: 12),
                          _statRow('CLOUD SYNCED:', audit.syncedCount,
                              AppColors.green, Icons.cloud_done),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Get.to(() => const ScannerView()),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('START SCANNING'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lightBlue,
                      foregroundColor: AppColors.navy,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Get.to(() => const ItemsView()),
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('VIEW ITEMS'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Get.to(() => const SyncSettingsView()),
                    icon: const Icon(Icons.cloud_sync_outlined),
                    label: const Text('SYNC & PROFILE'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
