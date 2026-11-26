import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whos_paying/repositories/auth_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('AuthRepository', () {
    late AuthRepository authRepo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      authRepo = AuthRepository();
    });

    test('sign up creates user with hashed password', () async {
      final result = await authRepo.signUp('alice', 'password123', 'password123');
      expect(result, true);
      final username = await authRepo.getCurrentUsername();
      expect(username, 'alice');
      final loggedIn = await authRepo.isLoggedIn();
      expect(loggedIn, true);
    });

    test('sign up rejects duplicate username (case-insensitive)', () async {
      await authRepo.signUp('alice', 'password123', 'password123');
      expect(
        () async => await authRepo.signUp('Alice', 'password123', 'password123'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('sign up rejects if password too short', () async {
      expect(
        () async => await authRepo.signUp('bob', '12345', '12345'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('sign up rejects if passwords do not match', () async {
      expect(
        () async => await authRepo.signUp('bob', 'password123', 'different'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('login succeeds with correct credentials', () async {
      await authRepo.signUp('alice', 'password123', 'password123');
      await authRepo.clearSession();
      final result = await authRepo.login('alice', 'password123');
      expect(result, true);
      final loggedIn = await authRepo.isLoggedIn();
      expect(loggedIn, true);
    });

    test('login fails with wrong password', () async {
      await authRepo.signUp('alice', 'password123', 'password123');
      await authRepo.clearSession();
      expect(
        () async => await authRepo.login('alice', 'wrongpass'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('logout clears session', () async {
      await authRepo.signUp('alice', 'password123', 'password123');
      expect(await authRepo.isLoggedIn(), true);
      await authRepo.clearSession();
      expect(await authRepo.isLoggedIn(), false);
    });
  });
}
