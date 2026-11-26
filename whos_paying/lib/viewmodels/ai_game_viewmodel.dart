import 'package:flutter/foundation.dart';

import '../models/generated_characteristic.dart';
import '../repositories/trait_bank_repository.dart';
import '../services/characteristic_generator.dart';

/// ViewModel for the AI-powered "who pays" flow. No widgets or BuildContext here.
class AiGameViewModel extends ChangeNotifier {
  AiGameViewModel({
    required TraitBankRepository repository,
    CharacteristicGenerator? generator,
  })  : _repository = repository,
        _generator = generator ?? CharacteristicGenerator();

  final TraitBankRepository _repository;
  final CharacteristicGenerator _generator;

  bool isLoading = true;
  String? error;
  List<String> occasions = [];
  String? selectedOccasion;

  List<GeneratedCharacteristic> results = [];
  int revealedCount = 0;

  // Remembered so "Spin again" reuses the same group.
  List<String> _genders = [];
  int _payers = 0;
  String? _occasionUsed;

  List<GeneratedCharacteristic> get visibleResults => results.take(revealedCount).toList();
  bool get allRevealed => results.isNotEmpty && revealedCount >= results.length;

  Future<void> init() async {
    try {
      await _repository.load();
      occasions = _repository.occasions;
      selectedOccasion ??= occasions.isNotEmpty ? occasions.first : null;
    } catch (_) {
      error = 'Could not load the AI data. Check assets/data/trait_bank.json.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectOccasion(String occasion) {
    selectedOccasion = occasion;
    notifyListeners();
  }

  /// [genders] is one entry per person: 'female', 'male' or 'other'.
  /// [typedOccasion] is optional free text; it is matched to the closest known
  /// occasion, or falls back to generic traits if nothing matches.
  /// Returns false and sets [error] if the input is invalid.
  bool generate({
    required List<String> genders,
    required int payers,
    String? typedOccasion,
  }) {
    error = null;
    final typed = typedOccasion?.trim() ?? '';
    final occasion = typed.isNotEmpty
        ? (_repository.resolveOccasion(typed) ?? typed.toLowerCase())
        : selectedOccasion;
    if (occasion == null) {
      error = 'Please choose an occasion.';
      notifyListeners();
      return false;
    }

    final counts = <String, int>{};
    for (final g in genders) {
      final k = g.toLowerCase();
      final key = (k == 'female' || k == 'male') ? k : 'other';
      counts[key] = (counts[key] ?? 0) + 1;
    }

    try {
      results = _generator.generate(
        bank: _repository.bank,
        occasion: occasion,
        genderCounts: counts,
        payers: payers,
      );
    } on ArgumentError catch (e) {
      error = e.message.toString();
      results = [];
      revealedCount = 0;
      notifyListeners();
      return false;
    }

    _genders = List<String>.of(genders);
    _payers = payers;
    _occasionUsed = occasion;
    revealedCount = 0;
    notifyListeners();
    return true;
  }

  void revealNext() {
    if (revealedCount < results.length) {
      revealedCount++;
      notifyListeners();
    }
  }

  /// New random characteristics for the same group and occasion.
  bool spinAgain() => generate(
        genders: _genders,
        payers: _payers,
        typedOccasion: _occasionUsed,
      );
}