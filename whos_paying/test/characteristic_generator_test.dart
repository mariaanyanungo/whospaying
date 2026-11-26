import 'package:flutter_test/flutter_test.dart';
import 'package:whos_paying/models/trait_bank.dart';
import 'package:whos_paying/services/characteristic_generator.dart';

TraitBank _bank() => TraitBank(
      occasions: {
        'wedding': const [
          TraitEntry(id: 'beard', category: 'facial_hair', score: 0.9, malePhrase: 'the guy with a beard'),
          TraitEntry(id: 'heels', category: 'footwear', score: 0.8, femalePhrase: 'the lady in heels'),
          TraitEntry(id: 'glasses', category: 'eyewear', score: 0.7, anyPhrase: 'the one wearing glasses'),
          TraitEntry(id: 'hat', category: 'headwear', score: 0.6, anyPhrase: 'the one wearing a hat or cap'),
        ],
      },
      generic: const [
        TraitEntry(id: 'tallest', category: 'sup_tallest', score: 0.25, anyPhrase: 'the tallest person', always: true),
        TraitEntry(id: 'shortest', category: 'sup_shortest', score: 0.25, anyPhrase: 'the shortest person', always: true),
        TraitEntry(id: 'first', category: 'sup_first', score: 0.25, anyPhrase: 'the one who arrived first', always: true),
        TraitEntry(id: 'last', category: 'sup_last', score: 0.25, anyPhrase: 'the one who arrived last', always: true),
        TraitEntry(id: 'smile', category: 'sup_smile', score: 0.25, anyPhrase: 'the one with the biggest smile', always: true),
      ],
    );

void main() {
  final generator = CharacteristicGenerator();
  final bank = _bank();

  test('returns exactly the requested number of distinct characteristics', () {
    for (var i = 0; i < 200; i++) {
      for (final n in [1, 2, 3]) {
        final r = generator.generate(
          bank: bank, occasion: 'wedding', genderCounts: {'female': 2, 'male': 2}, payers: n);
        expect(r.length, n);
        expect(r.map((c) => c.text).toSet().length, n);
      }
    }
  });

  test('all-female group never gets male-only traits', () {
    for (var i = 0; i < 200; i++) {
      final r = generator.generate(
        bank: bank, occasion: 'wedding', genderCounts: {'female': 4}, payers: 3);
      expect(r.any((c) => c.text.contains('beard')), isFalse);
    }
  });

  test('all-male group never gets female-only traits', () {
    for (var i = 0; i < 200; i++) {
      final r = generator.generate(
        bank: bank, occasion: 'wedding', genderCounts: {'male': 4}, payers: 3);
      expect(r.any((c) => c.text.contains('heels')), isFalse);
    }
  });

  test('unknown occasion still works using generic traits', () {
    final r = generator.generate(
      bank: bank, occasion: 'something new', genderCounts: {'male': 2, 'female': 1}, payers: 2);
    expect(r.length, 2);
    expect(r.every((c) => c.alwaysApplies), isTrue);
  });

  test('rejects invalid input', () {
    expect(() => generator.generate(bank: bank, occasion: 'wedding', genderCounts: {'male': 3}, payers: 0),
        throwsArgumentError);
    expect(() => generator.generate(bank: bank, occasion: 'wedding', genderCounts: {'male': 3}, payers: 4),
        throwsArgumentError);
    expect(() => generator.generate(bank: bank, occasion: 'wedding', genderCounts: {'male': 1}, payers: 1),
        throwsArgumentError);
  });
}