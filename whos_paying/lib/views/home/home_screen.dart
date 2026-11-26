import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/app_logo.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../setup/group_setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.hotPink,
            AppColors.brightPurple,
            AppColors.electricPurple,
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xxxl),
                const AppLogo(fontSize: 40),
                const SizedBox(height: AppSpacing.xxxl),
                Consumer<AuthViewModel>(
                  builder: (context, authViewModel, child) {
                    return CustomCard(
                      child: Column(
                        children: [
                          Text(
                            'Hi, ${authViewModel.currentUsername ?? "User"}!',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const Text(
                            'Ready to settle the bill?',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          CustomButton(
                            text: 'Start New Game',
                            backgroundColor: AppColors.brightCyan,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const GroupSetupScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          CustomButton(
                            text: 'Logout',
                            backgroundColor: AppColors.brightRed,
                            onPressed: () async {
                              await authViewModel.logout();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
