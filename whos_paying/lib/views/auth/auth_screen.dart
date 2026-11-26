import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/app_logo.dart';
import '../../viewmodels/auth_viewmodel.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loginUsernameController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _signupUsernameController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupConfirmPasswordController = TextEditingController();
  bool _loginPasswordVisible = false;
  bool _signupPasswordVisible = false;
  bool _signupConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginUsernameController.dispose();
    _loginPasswordController.dispose();
    _signupUsernameController.dispose();
    _signupPasswordController.dispose();
    _signupConfirmPasswordController.dispose();
    super.dispose();
  }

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xxxl),
                const AppLogo(fontSize: 40),
                const SizedBox(height: AppSpacing.xxxl),
                CustomCard(
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tabController,
                        labelColor: AppColors.electricPurple,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: AppColors.hotPink,
                        indicatorWeight: 3,
                        tabs: const [
                          Tab(text: 'Login'),
                          Tab(text: 'Sign Up'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      SizedBox(
                        height: 400,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildLoginForm(),
                            _buildSignupForm(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        if (authViewModel.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(authViewModel.errorMessage!),
                backgroundColor: AppColors.brightRed,
              ),
            );
            authViewModel.clearError();
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Username', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _loginUsernameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter username',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _loginPasswordController,
              obscureText: !_loginPasswordVisible,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: 'Enter password',
                suffixIcon: IconButton(
                  icon: Icon(
                    _loginPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _loginPasswordVisible = !_loginPasswordVisible;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            CustomButton(
              text: 'Login',
              isLoading: authViewModel.isLoading,
              onPressed: () {
                authViewModel.login(
                  _loginUsernameController.text,
                  _loginPasswordController.text,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSignupForm() {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        if (authViewModel.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(authViewModel.errorMessage!),
                backgroundColor: AppColors.brightRed,
              ),
            );
            authViewModel.clearError();
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Username', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _signupUsernameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter username',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _signupPasswordController,
              obscureText: !_signupPasswordVisible,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: 'Min 6 characters',
                suffixIcon: IconButton(
                  icon: Icon(
                    _signupPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _signupPasswordVisible = !_signupPasswordVisible;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _signupConfirmPasswordController,
              obscureText: !_signupConfirmPasswordVisible,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: 'Confirm password',
                suffixIcon: IconButton(
                  icon: Icon(
                    _signupConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _signupConfirmPasswordVisible = !_signupConfirmPasswordVisible;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            CustomButton(
              text: 'Sign Up',
              isLoading: authViewModel.isLoading,
              onPressed: () {
                authViewModel.signUp(
                  _signupUsernameController.text,
                  _signupPasswordController.text,
                  _signupConfirmPasswordController.text,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
