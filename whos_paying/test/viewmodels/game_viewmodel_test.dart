import 'package:flutter_test/flutter_test.dart';
import 'package:whos_paying/models/person.dart';
import 'package:whos_paying/models/gender.dart';
import 'package:whos_paying/repositories/characteristic_repository.dart';
import 'package:whos_paying/viewmodels/game_viewmodel.dart';

void main() {
  group('GameViewModel', () {
    late CharacteristicRepository repo;
    late GameViewModel viewModel;
    late List<Person> group;

    setUp(() {
      repo = CharacteristicRepository();
      viewModel = GameViewModel(characteristicRepository: repo);
      group = [
        Person(gender: Gender.male),
        Person(gender: Gender.female),
        Person(gender: Gender.other),
      ];
    });

    test('startGame generates results', () {
      viewModel.startGame(group, 2);
      expect(viewModel.results.length, 2);
      expect(viewModel.hasResults, true);
    });

    test('spinAgain generates new results', () {
      viewModel.startGame(group, 2);
      viewModel.spinAgain();
      expect(viewModel.results.length, 2);
      // Could be same by chance, but structure is correct
      expect(viewModel.allRevealed, false);
      expect(viewModel.currentIndex, -1);
    });

    test('nextReveal advances through results', () {
      viewModel.startGame(group, 2);
      expect(viewModel.currentIndex, -1);
      viewModel.nextReveal();
      expect(viewModel.currentIndex, 0);
      expect(viewModel.allRevealed, false);
      viewModel.nextReveal();
      expect(viewModel.allRevealed, true);
    });

    test('reset clears state', () {
      viewModel.startGame(group, 2);
      viewModel.nextReveal();
      viewModel.reset();
      expect(viewModel.results.isEmpty, true);
      expect(viewModel.hasResults, false);
      expect(viewModel.allRevealed, false);
    });
  });
}
