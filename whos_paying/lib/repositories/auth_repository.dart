import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthRepository {
  static const String _usersKey = 'users';
  static const String _sessionKey = 'session';
  static const String _currentUsernameKey = 'current_username';

  // Hash password with salt using SHA-256
  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode(password + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (i) => random.nextInt(256));
    return base64.encode(bytes);
  }

  Map<String, dynamic> _userToJson(User user) {
    return {
      'username': user.username.toLowerCase(),
      'passwordHash': user.passwordHash,
      'salt': user.salt,
    };
  }

  User _userFromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'] as String,
      passwordHash: json['passwordHash'] as String,
      salt: json['salt'] as String,
    );
  }

  Future<List<User>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return [];
    final List<dynamic> decoded = json.decode(usersJson);
    return decoded.map((e) => _userFromJson(e)).toList();
  }

  Future<void> _saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(users.map((u) => _userToJson(u)).toList());
    await prefs.setString(_usersKey, encoded);
  }

  Future<bool> signUp(String username, String password, String confirmPassword) async {
    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      throw ArgumentError('All fields are required');
    }
    if (password.length < 6) {
      throw ArgumentError('Password must be at least 6 characters');
    }
    if (password != confirmPassword) {
      throw ArgumentError('Passwords do not match');
    }

    final normalizedUsername = username.trim();
    if (normalizedUsername.isEmpty) {
      throw ArgumentError('Username cannot be empty');
    }

    final users = await _getUsers();
    // Check for duplicate username (case-insensitive)
    for (final user in users) {
      if (user.username == normalizedUsername.toLowerCase()) {
        throw ArgumentError('Username already taken');
      }
    }

    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);
    final newUser = User(
      username: normalizedUsername.toLowerCase(),
      passwordHash: passwordHash,
      salt: salt,
    );

    users.add(newUser);
    await _saveUsers(users);
    await setSession(normalizedUsername);
    return true;
  }

  Future<bool> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      throw ArgumentError('All fields are required');
    }

    final normalizedUsername = username.trim().toLowerCase();
    final users = await _getUsers();

    for (final user in users) {
      if (user.username == normalizedUsername) {
        final hash = _hashPassword(password, user.salt);
        if (hash == user.passwordHash) {
          await setSession(username);
          return true;
        } else {
          throw ArgumentError('Wrong password');
        }
      }
    }
    throw ArgumentError('Username not found');
  }

  Future<void> setSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, true);
    await prefs.setString(_currentUsernameKey, username.trim());
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_currentUsernameKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sessionKey) ?? false;
  }

  Future<String?> getCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUsernameKey);
  }
}
