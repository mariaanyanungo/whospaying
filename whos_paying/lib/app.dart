import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'views/auth/auth_screen.dart';
import 'views/home/home_screen.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'package:provider/provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WhosPaying',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: Consumer<AuthViewModel>(
        builder: (context, authViewModel, child) {
          if (authViewModel.isLoading) {
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFF006E),
                    Color(0xFF8338EC),
                  ],
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          return authViewModel.isLoggedIn ? const HomeScreen() : const AuthScreen();
        },
      ),
    );
  }
}
