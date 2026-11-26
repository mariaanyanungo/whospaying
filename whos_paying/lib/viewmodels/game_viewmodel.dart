import 'dart:math';
import 'package:flutter/material.dart';
import '../models/person.dart';
import '../repositories/characteristic_repository.dart';

class GameViewModel extends ChangeNotifier {
  final CharacteristicRepository characteristicRepository;
  
  GameViewModel({required this.characteristicRepository});
  
  List<Person> _group = [];
  int _numPayers = 1;
  List<String> _results = [];
  int _currentIndex = -1; // -1 means not revealed, 0..n-1 for revealed
  bool _allRevealed = false;
  bool _isAnimating = false;
  
  List<Person> get group => _group;
  int get numPayers => _numPayers;
  List<String> get results => _results;
  int get currentIndex => _currentIndex;
  bool get allRevealed => _allRevealed;
  bool get isAnimating => _isAnimating;
  bool get hasResults => _results.isNotEmpty;
  
  // Current revealed characteristic (for reveal screen)
  String? get currentCharacteristic {
    if (_currentIndex >= 0 && _currentIndex < _results.length) {
      return _results[_currentIndex];
    }
    return null;
  }
  
  // Count of revealed
  int get revealedCount {
    if (_allRevealed) return _results.length;
    return _currentIndex + 1 > _results.length ? _results.length : max(0, _currentIndex + 1);
  }
  
  void startGame(List<Person> group, int numPayers) {
    _group = List.from(group);
    _numPayers = numPayers;
    _generateResults();
    _currentIndex = -1;
    _allRevealed = false;
    notifyListeners();
  }
  
  void _generateResults() {
    _results = characteristicRepository.selectPayers(_group, _numPayers, Random());
    notifyListeners();
  }
  
  void spinAgain() {
    _generateResults();
    _currentIndex = -1;
    _allRevealed = false;
    notifyListeners();
  }
  
  void nextReveal() {
    if (_isAnimating) return;
    if (_allRevealed) return;
    
    _isAnimating = true;
    notifyListeners();
    
    // Simulate animation delay handled by UI; just advance
    _currentIndex++;
    if (_currentIndex >= _results.length - 1) {
      _allRevealed = true;
    }
    _isAnimating = false;
    notifyListeners();
  }
  
  void reset() {
    _group = [];
    _numPayers = 1;
    _results = [];
    _currentIndex = -1;
    _allRevealed = false;
    _isAnimating = false;
    notifyListeners();
  }
}
