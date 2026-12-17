import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../controllers/audit_controller.dart';
import '../../models/audit_item.dart';
import '../scanner/scanner_view.dart';
import '../settings/sync_settings_view.dart';

class ItemsView extends StatelessWidget {
  const ItemsView({super.key});

  Future<void> _showEditDialog(
      BuildContext context, AuditController audit, AuditItem item) async {
    final nameController = TextEditingController(text: item.name);
    final qtyController = TextEditingController(text: '${item.qty}');

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit ${item.sku}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final newName = nameController.text.trim();
              final newQty = int.tryParse(qtyController.text.trim()) ?? item.qty;
              await audit.updateItem(item, name: newName, qty: newQty);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
    nameController.dispose();
    qtyController.dispose();
  }

  Widget _buildItemCard(
      BuildContext context, AuditController audit, AuditItem item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: () => _showEditDialog(context, audit, item),
        leading: const Icon(Icons.qr_code_2, size: 32, color: AppColors.navy),
        title: Text(
          item.name,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.sku} · ${item.time}',
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: item.isSynced ? AppColors.green : Colors.white,
                    border: Border.all(
                      color: item.isSynced ? AppColors.green : AppColors.orange,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.isSynced ? 'Synced' : 'Pending',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: item.isSynced ? Colors.white : AppColors.orange,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => audit.updateItem(item, qty: item.qty - 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        'Qty ${item.qty}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => audit.updateItem(item, qty: item.qty + 1),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.red),
          onPressed: () => audit.deleteItem(item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuditController audit = Get.find<AuditController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        title: const Text('Audit Items'),
        actions: [
          Obx(
            () => TextButton.icon(
              onPressed: audit.cycleFilter,
              icon: const Icon(Icons.filter_list, color: Colors.white),
              label: Text(audit.filter.value,
                  style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search SKU or name...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => audit.searchText.value = value,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                final visibleItems = audit.visibleItems;
                if (visibleItems.isEmpty) {
                  return const Center(
                    child: Text(
                      'No items found.\nScan or add an SKU to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: visibleItems.length,
                  itemBuilder: (itemContext, index) =>
                      _buildItemCard(itemContext, audit, visibleItems[index]),
                );
              }),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Get.to(() => const SyncSettingsView()),
                child: const Text('SYNC TO CLOUD'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightBlue,
                  foregroundColor: AppColors.navy,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Get.to(() => const ScannerView()),
                child: const Text('+ SCAN MORE ITEMS'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
