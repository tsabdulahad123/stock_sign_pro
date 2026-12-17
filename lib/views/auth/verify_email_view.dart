import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../controllers/auth_controller.dart';

class VerifyEmailView extends StatelessWidget {
  const VerifyEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('Verify Email'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: auth.logout,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Obx(() {
            final email = auth.currentUser.value?.email ?? 'your email';
            final err = auth.errorMessage.value;
            final info = auth.infoMessage.value;
            final loading = auth.isLoading.value;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.lightBlue,
                  child: Icon(Icons.mark_email_unread_outlined,
                      size: 38, color: AppColors.navy),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Verify Your Email Address',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'A verification link has been sent to:\n$email\n\nOpen the link in your inbox (or spam folder), then tap below to continue.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.grey),
                ),
                const SizedBox(height: 18),
                if (err.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      err,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.red, fontSize: 13),
                    ),
                  ),
                if (info.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.green.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      info,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.green, fontSize: 13),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: loading ? null : auth.checkEmailVerified,
                    icon: const Icon(Icons.verified_outlined),
                    label: Text(
                      loading ? 'CHECKING...' : "I'VE VERIFIED MY EMAIL",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: loading ? null : auth.resendVerificationEmail,
                    child: const Text('RESEND VERIFICATION EMAIL'),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.green,
                    ),
                    onPressed: loading ? null : auth.skipEmailVerificationForDev,
                    child: const Text('SKIP / DEMO VERIFY (BYPASS)'),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: loading ? null : auth.logout,
                  child: const Text(
                    'Use a different account',
                    style: TextStyle(color: AppColors.grey),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
