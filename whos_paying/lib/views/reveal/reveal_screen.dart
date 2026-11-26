import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/app_logo.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../results/results_screen.dart';

class RevealScreen extends StatefulWidget {
  const RevealScreen({super.key});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.reveal,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _rotationAnimation = Tween<double>(
      begin: -0.3,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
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
          title: const Text('Reveal Time!', style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Consumer<GameViewModel>(
              builder: (context, viewModel, child) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppLogo(fontSize: 32),
                    const SizedBox(height: AppSpacing.xxxl),
                    if (viewModel.results.isNotEmpty) ...[
                      Text(
                        'Payer ${viewModel.currentIndex + 1 >= viewModel.results.length && viewModel.allRevealed ? viewModel.results.length : (viewModel.currentIndex >= 0 ? viewModel.currentIndex + 1 : 1)} of ${viewModel.results.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: disableAnimations ? 1.0 : _scaleAnimation.value,
                            child: Transform.rotate(
                              angle: disableAnimations ? 0.0 : _rotationAnimation.value,
                              child: child,
                            ),
                          );
                        },
                        child: CustomCard(
                          padding: const EdgeInsets.all(AppSpacing.xxxl),
                          child: Center(
                            child: Text(
                              viewModel.currentCharacteristic ?? viewModel.results[0],
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      if (!viewModel.allRevealed)
                        CustomButton(
                          text: 'Reveal next',
                          backgroundColor: AppColors.sunnyYellow,
                          textColor: AppColors.textDark,
                          onPressed: () {
                            _controller.reset();
                            _controller.forward();
                            viewModel.nextReveal();
                          },
                        )
                      else
                        CustomButton(
                          text: 'See Results',
                          backgroundColor: AppColors.limeGreen,
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ResultsScreen(),
                              ),
                            );
                          },
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
