import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whos_paying/repositories/auth_repository.dart';
import 'package:whos_paying/viewmodels/auth_viewmodel.dart';
import 'package:whos_paying/views/auth/auth_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AuthScreen shows login and signup tabs', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final authRepo = AuthRepository();
    final authViewModel = AuthViewModel(authRepository: authRepo);

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: authViewModel,
          child: const AuthScreen(),
        ),
      ),
    );

    // Look for Tab labels - they appear in TabBar
    expect(find.textContaining('Login'), findsAtLeastNWidgets(1));
    expect(find.textContaining('Sign Up'), findsAtLeastNWidgets(1));
  });
}
