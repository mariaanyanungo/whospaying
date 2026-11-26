import 'gender.dart';

class Person {
  final String? name;
  final Gender gender;

  const Person({
    this.name,
    required this.gender,
  });

  Person copyWith({
    String? name,
    Gender? gender,
  }) {
    return Person(
      name: name ?? this.name,
      gender: gender ?? this.gender,
    );
  }
}
