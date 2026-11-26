class User {
  final String username;
  final String passwordHash;
  final String salt;

  const User({
    required this.username,
    required this.passwordHash,
    required this.salt,
  });
}
