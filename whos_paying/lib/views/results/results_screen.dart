import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/app_logo.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/group_setup_viewmodel.dart';
import '../setup/group_setup_screen.dart';
import '../reveal/reveal_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.slow,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.bounceOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;
    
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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Results', style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Consumer<GameViewModel>(
              builder: (context, viewModel, child) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: disableAnimations ? 1.0 : _scaleAnimation.value,
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      const AppLogo(fontSize: 32),
                      const SizedBox(height: AppSpacing.xl),
                      CustomCard(
                        child: Column(
                          children: [
                            const Text(
                              '💸 Who Pays! 💸',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: viewModel.results.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                  child: Container(
                                    padding: const EdgeInsets.all(AppSpacing.lg),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.sunnyYellow,
                                          Color(0xFFFFB347),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(AppBorderRadius.md),
                                      border: Border.all(
                                        color: AppColors.textDark,
                                        width: 3,
                                      ),
                                    ),
                                    child: Text(
                                      '${index + 1}. ${viewModel.results[index]}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                              ),
                              child: const Text(
                                'If two people match, settle it with rock-paper-scissors!',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.textDark,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      CustomButton(
                        text: 'Spin again',
                        backgroundColor: AppColors.brightCyan,
                        onPressed: () {
                          viewModel.spinAgain();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RevealScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomButton(
                        text: 'New group',
                        backgroundColor: AppColors.hotPink,
                        onPressed: () {
                          final groupSetupViewModel = context.read<GroupSetupViewModel>();
                          groupSetupViewModel.reset();
                          viewModel.reset();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const GroupSetupScreen(),
                            ),
                            (route) => route.isFirst,
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
