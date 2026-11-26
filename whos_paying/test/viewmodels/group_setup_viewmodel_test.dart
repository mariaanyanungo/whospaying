import 'package:flutter_test/flutter_test.dart';
import 'package:whos_paying/models/gender.dart';
import 'package:whos_paying/viewmodels/group_setup_viewmodel.dart';

void main() {
  group('GroupSetupViewModel', () {
    late GroupSetupViewModel viewModel;

    setUp(() {
      viewModel = GroupSetupViewModel();
    });

    test('initial state has 2 people, 1 payer', () {
      expect(viewModel.numberOfPeople, 2);
      expect(viewModel.numberOfPayers, 1);
      expect(viewModel.people.length, 2);
    });

    test('setNumberOfPeople updates correctly', () {
      viewModel.setNumberOfPeople(4);
      expect(viewModel.numberOfPeople, 4);
      expect(viewModel.people.length, 4);
    });

    test('setNumberOfPayers updates correctly', () {
      viewModel.setNumberOfPayers(2);
      expect(viewModel.numberOfPayers, 2);
    });

    test('validation fails for < 2 people', () {
      viewModel.setNumberOfPeople(1);
      final result = viewModel.validate();
      expect(result, false);
      expect(viewModel.errorMessage, isNotNull);
    });

    test('validation fails if payers < 1', () {
      viewModel.setNumberOfPayers(0);
      final result = viewModel.validate();
      expect(result, false);
    });

    test('validation fails if payers > people', () {
      viewModel.setNumberOfPeople(2);
      viewModel.setNumberOfPayers(3);
      final result = viewModel.validate();
      expect(result, false);
    });

    test('validation passes for valid input', () {
      viewModel.setNumberOfPeople(3);
      viewModel.setNumberOfPayers(2);
      final result = viewModel.validate();
      expect(result, true);
    });

    test('setPersonGender updates gender', () {
      viewModel.setPersonGender(0, Gender.female);
      expect(viewModel.people[0].gender, Gender.female);
    });
  });
}
