import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whos_paying/repositories/auth_repository.dart';
import 'package:whos_paying/viewmodels/auth_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthViewModel', () {
    late AuthRepository authRepo;
    late AuthViewModel authViewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      authRepo = AuthRepository();
      authViewModel = AuthViewModel(authRepository: authRepo);
    });

    test('initial state is not logged in', () async {
      await authViewModel.checkSession();
      expect(authViewModel.isLoggedIn, false);
    });

    test('login sets logged in state on success', () async {
      await authRepo.signUp('alice', 'password123', 'password123');
      await authRepo.clearSession();
      await authViewModel.login('alice', 'password123');
      expect(authViewModel.isLoggedIn, true);
    });

    test('login sets error on failure', () async {
      await authViewModel.login('wrong', 'wrongpass');
      expect(authViewModel.isLoggedIn, false);
      expect(authViewModel.errorMessage, isNotNull);
    });

    test('logout clears state', () async {
      await authRepo.signUp('alice', 'password123', 'password123');
      await authViewModel.logout();
      expect(authViewModel.isLoggedIn, false);
    });
  });
}
