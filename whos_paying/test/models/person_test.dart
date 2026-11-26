import 'package:flutter_test/flutter_test.dart';
import 'package:whos_paying/models/person.dart';
import 'package:whos_paying/models/gender.dart';

void main() {
  group('Person', () {
    test('creates person with gender', () {
      final person = Person(gender: Gender.male);
      expect(person.gender, Gender.male);
    });

    test('copyWith updates fields', () {
      final person = Person(gender: Gender.male, name: 'Alice');
      final updated = person.copyWith(name: 'Bob');
      expect(updated.name, 'Bob');
      expect(updated.gender, Gender.male);
    });
  });
}
