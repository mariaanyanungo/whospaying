import 'dart:math';

import '../models/generated_characteristic.dart';
import '../models/trait_bank.dart';

/// Pure Dart (no Flutter): turns the trained trait scores into N distinct,
/// gender-aware characteristics. The random draw stays here, not in the AI data.
class CharacteristicGenerator {
  CharacteristicGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<GeneratedCharacteristic> generate({
    required TraitBank bank,
    required String occasion,
    required Map<String, int> genderCounts, // keys: 'female', 'male', 'other'
    required int payers,
  }) {
    final counts = <String, int>{
      for (final e in genderCounts.entries)
        if (e.value > 0) e.key.toLowerCase(): e.value,
    };
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    if (total < 2) {
      throw ArgumentError('The group needs at least 2 people.');
    }
    if (payers < 1 || payers > total) {
      throw ArgumentError('Number of payers must be between 1 and the number of people.');
    }
    final present = counts.keys.toSet();

    // Candidates: model-scored traits that can apply to this group + generic fallbacks.
    final candidates = <_Candidate>[];
    for (final entry in bank.entriesFor(occasion)) {
      if (entry.score <= 0) continue;
      final phrase = _phrase(entry, present);
      if (phrase != null) candidates.add(_Candidate(entry, phrase));
    }
    for (final g in bank.generic) {
      if (g.anyPhrase != null) candidates.add(_Candidate(g, g.anyPhrase!));
    }

    // Weighted pick without replacement, one per category first, then relax if needed.
    final chosen = <_Candidate>[];
    final usedCategories = <String>{};
    final pool = List<_Candidate>.of(candidates);
    for (final relax in [false, true]) {
      while (chosen.length < payers && pool.isNotEmpty) {
        final usable = relax
            ? List<_Candidate>.of(pool)
            : pool.where((c) => !usedCategories.contains(c.entry.category)).toList();
        if (usable.isEmpty) break;
        final pick = _pickWeighted(usable);
        pool.remove(pick);
        chosen.add(pick);
        usedCategories.add(pick.entry.category);
      }
    }

    final unusedGeneric = bank.generic
        .where((g) => g.anyPhrase != null && !usedCategories.contains(g.category))
        .toList();

    return chosen.map((c) {
      final needsFallback = !c.entry.always && unusedGeneric.isNotEmpty;
      return GeneratedCharacteristic(
        text: c.phrase,
        alwaysApplies: c.entry.always,
        relevance: c.entry.score,
        source: c.entry.source,
        fallback: needsFallback
            ? unusedGeneric[_random.nextInt(unusedGeneric.length)].anyPhrase
            : null,
      );
    }).toList();
  }

  /// Picks the wording that fits the genders present, or null if the trait
  /// cannot apply to anyone in the group (e.g. a beard in an all-female group).
  String? _phrase(TraitEntry e, Set<String> present) {
    if (present.length == 1) {
      final g = present.first;
      final gendered = g == 'female'
          ? e.femalePhrase
          : g == 'male'
              ? e.malePhrase
              : null;
      return gendered ?? e.anyPhrase;
    }
    if (e.anyPhrase != null) return e.anyPhrase;
    final options = <String>[
      if (present.contains('female') && e.femalePhrase != null) e.femalePhrase!,
      if (present.contains('male') && e.malePhrase != null) e.malePhrase!,
    ];
    return options.isEmpty ? null : options[_random.nextInt(options.length)];
  }

  _Candidate _pickWeighted(List<_Candidate> pool) {
    final weights =
        pool.map((c) => pow(c.entry.score + 0.05, 1.5).toDouble()).toList();
    final sum = weights.fold<double>(0, (a, b) => a + b);
    var r = _random.nextDouble() * sum;
    for (var i = 0; i < pool.length; i++) {
      r -= weights[i];
      if (r <= 0) return pool[i];
    }
    return pool.last;
  }
}

class _Candidate {
  _Candidate(this.entry, this.phrase);
  final TraitEntry entry;
  final String phrase;
}