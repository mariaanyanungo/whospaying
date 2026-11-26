import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:whos_paying/models/person.dart';
import 'package:whos_paying/models/gender.dart';
import 'package:whos_paying/repositories/characteristic_repository.dart';

void main() {
  group('CharacteristicRepository', () {
    late CharacteristicRepository repo;

    setUp(() {
      repo = CharacteristicRepository();
    });

    test('produces exactly N characteristics', () {
      final group = [
        Person(gender: Gender.male),
        Person(gender: Gender.female),
        Person(gender: Gender.other),
      ];
      final result = repo.selectPayers(group, 2, Random(123));
      expect(result.length, 2);
    });

    test('all characteristics are unique', () {
      final group = [
        Person(gender: Gender.male),
        Person(gender: Gender.female),
        Person(gender: Gender.male),
        Person(gender: Gender.female),
      ];
      final result = repo.selectPayers(group, 3, Random(42));
      expect(result.toSet().length, result.length);
    });

    test('all-female group never gets male-specific characteristics', () {
      final group = [
        Person(gender: Gender.female),
        Person(gender: Gender.female),
        Person(gender: Gender.female),
      ];
      // Run many times to be sure
      for (int i = 0; i < 100; i++) {
        final result = repo.selectPayers(group, 2, Random(i));
        for (final r in result) {
          expect(r.toLowerCase().contains('guy') || r.toLowerCase().contains('beard'), false);
        }
      }
    });

    test('all-male group never gets female-specific characteristics', () {
      final group = [
        Person(gender: Gender.male),
        Person(gender: Gender.male),
        Person(gender: Gender.male),
      ];
      for (int i = 0; i < 100; i++) {
        final result = repo.selectPayers(group, 2, Random(i));
        for (final r in result) {
          expect(r.toLowerCase().contains('lady') || r.toLowerCase().contains('braids'), false);
        }
      }
    });

    test('always produces results for valid group', () {
      final group = [
        Person(gender: Gender.other),
        Person(gender: Gender.other),
      ];
      final result = repo.selectPayers(group, 1, Random(5));
      expect(result.isNotEmpty, true);
    });

    test('throws if payers > people', () {
      final group = [
        Person(gender: Gender.male),
        Person(gender: Gender.female),
      ];
      expect(
        () => repo.selectPayers(group, 3),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws if group has < 2 people', () {
      final group = [Person(gender: Gender.male)];
      expect(
        () => repo.selectPayers(group, 1),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws if payers < 1', () {
      final group = [
        Person(gender: Gender.male),
        Person(gender: Gender.female),
      ];
      expect(
        () => repo.selectPayers(group, 0),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
