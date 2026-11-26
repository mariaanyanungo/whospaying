import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/trait_bank.dart';

class TraitBankRepository {
  TraitBankRepository({this.assetPath = 'assets/data/trait_bank.json'});

  final String assetPath;
  TraitBank? _bank;

  TraitBank get bank {
    final b = _bank;
    if (b == null) throw StateError('TraitBankRepository.load() has not finished yet.');
    return b;
  }

  Future<TraitBank> load() async {
    if (_bank != null) return _bank!;
    final raw = await rootBundle.loadString(assetPath);
    _bank = TraitBank.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _bank!;
  }

  /// Occasion names known to the trained model, e.g. "restaurant dinner".
  List<String> get occasions => bank.occasions.keys.toList();

  /// Matches typed text (e.g. "Dinner at a restaurant") to the closest known occasion.
  /// Returns null if nothing is close.
  String? resolveOccasion(String input) {
    final q = input.trim().toLowerCase();
    if (q.isEmpty) return null;
    final keys = bank.occasions.keys;
    if (bank.occasions.containsKey(q)) return q;
    for (final k in keys) {
      if (k.contains(q) || q.contains(k)) return k;
    }
    final words = q.split(RegExp(r'\s+')).toSet();
    String? best;
    var bestOverlap = 0;
    for (final k in keys) {
      final overlap = k.split(' ').toSet().intersection(words).length;
      if (overlap > bestOverlap) {
        best = k;
        bestOverlap = overlap;
      }
    }
    return best;
  }

  /// "restaurant dinner" -> "Restaurant Dinner"
  static String displayName(String occasion) => occasion
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}