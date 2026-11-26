import 'package:flutter/material.dart';
import '../models/person.dart';
import '../models/gender.dart';

class GroupSetupViewModel extends ChangeNotifier {
  int _numberOfPeople = 2;
  int _numberOfPayers = 1;
  List<Person> _people = [];
  String? _errorMessage;
  
  int get numberOfPeople => _numberOfPeople;
  int get numberOfPayers => _numberOfPayers;
  List<Person> get people => _people;
  String? get errorMessage => _errorMessage;
  
  void setNumberOfPeople(int count) {
    _numberOfPeople = count;
    _errorMessage = null;
    _generatePeopleList();
    notifyListeners();
  }
  
  void setNumberOfPayers(int count) {
    _numberOfPayers = count;
    _errorMessage = null;
    notifyListeners();
  }
  
  void _generatePeopleList() {
    final peopleCount = _numberOfPeople < 0 ? 0 : _numberOfPeople;
    _people = List.generate(
      peopleCount,
      (index) => Person(gender: Gender.male),
    );
    notifyListeners();
  }
  
  void setPersonGender(int index, Gender gender) {
    if (index >= 0 && index < _people.length) {
      _people[index] = _people[index].copyWith(gender: gender);
      notifyListeners();
    }
  }
  
  void setPersonName(int index, String name) {
    if (index >= 0 && index < _people.length) {
      _people[index] = _people[index].copyWith(name: name.isEmpty ? null : name);
      notifyListeners();
    }
  }
  
  bool validate() {
    if (_numberOfPeople < 2) {
      _errorMessage = 'Group must have at least 2 people';
      notifyListeners();
      return false;
    }
    if (_numberOfPayers < 1) {
      _errorMessage = 'Number of payers must be at least 1';
      notifyListeners();
      return false;
    }
    if (_numberOfPayers > _numberOfPeople) {
      _errorMessage = 'Number of payers cannot exceed number of people';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  void reset() {
    _numberOfPeople = 2;
    _numberOfPayers = 1;
    _people = [];
    _errorMessage = null;
    _generatePeopleList();
    notifyListeners();
  }
  
  GroupSetupViewModel() {
    _generatePeopleList();
  }
}
