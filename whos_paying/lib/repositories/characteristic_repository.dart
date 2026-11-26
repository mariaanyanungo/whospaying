import 'dart:math';
import '../models/characteristic.dart';
import '../models/person.dart';
import '../models/gender.dart';

class GroupComposition {
  final bool hasMale;
  final bool hasFemale;
  final bool hasOther;
  final int totalPeople;

  const GroupComposition({
    required this.hasMale,
    required this.hasFemale,
    required this.hasOther,
    required this.totalPeople,
  });
}

class CharacteristicRepository {
  // Build characteristic pool - fun, observable, friendly. No body weight, skin color, disability, religion.
  List<Characteristic> getPool() {
    return const [
      // Universal/superlatives - always apply to someone
      Characteristic(text: 'the tallest person'),
      Characteristic(text: 'the shortest person'),
      Characteristic(text: 'the person with the longest hair'),
      Characteristic(text: 'the person with the shortest hair'),
      Characteristic(text: 'the person with the biggest smile'),
      Characteristic(text: 'the person with the lowest phone battery'),
      Characteristic(text: 'the person who arrived first'),
      Characteristic(text: 'the person who arrived last'),
      Characteristic(text: 'the first to say "I\'m hungry"'),
      Characteristic(text: 'the person wearing the brightest color'),
      Characteristic(text: 'the person wearing the darkest clothes'),
      Characteristic(text: 'the person wearing glasses'),
      Characteristic(text: 'the person wearing a watch'),
      Characteristic(text: 'the person wearing a hat or cap'),
      Characteristic(text: 'the person wearing sneakers'),
      Characteristic(text: 'the person wearing the most colorful outfit'),
      Characteristic(text: 'the person wearing the most jewelry'),
      Characteristic(text: 'the person whose birthday is closest to today'),
      
      // Male-specific
      Characteristic(text: 'the guy with a beard', requiresMale: true),
      Characteristic(text: 'the guy with the coolest hoodie', requiresMale: true),
      
      // Female-specific
      Characteristic(text: 'the lady with braids', requiresFemale: true),
      Characteristic(text: 'the lady with the prettiest nails', requiresFemale: true),
      
      // Mixed - gendered context but must be careful; these are phrased generally
      // Keep as neutral where possible; add a few more neutral fun ones
      Characteristic(text: 'the most talkative person'),
      Characteristic(text: 'the quietest person'),
      Characteristic(text: 'the person with the loudest laugh'),
      Characteristic(text: 'the person holding all the food'),
      Characteristic(text: 'the person taking the most photos'),
    ];
  }

  GroupComposition analyzeGroup(List<Person> group) {
    bool hasMale = false;
    bool hasFemale = false;
    bool hasOther = false;

    for (final person in group) {
      if (person.gender == Gender.male) hasMale = true;
      if (person.gender == Gender.female) hasFemale = true;
      if (person.gender == Gender.other) hasOther = true;
    }

    return GroupComposition(
      hasMale: hasMale,
      hasFemale: hasFemale,
      hasOther: hasOther,
      totalPeople: group.length,
    );
  }

  List<Characteristic> getCandidatePool(List<Person> group) {
    final composition = analyzeGroup(group);
    final pool = getPool();
    final candidates = <Characteristic>[];

    for (final char in pool) {
      // Check gender requirements
      if (char.requiresMale && !composition.hasMale) {
        continue;
      }
      if (char.requiresFemale && !composition.hasFemale) {
        continue;
      }
      candidates.add(char);
    }

    // If somehow empty, add universal fallbacks
    if (candidates.isEmpty) {
      candidates.addAll([
        const Characteristic(text: 'the tallest person'),
        const Characteristic(text: 'the person with the longest hair'),
        const Characteristic(text: 'the person who arrived first'),
        const Characteristic(text: 'the person with the biggest smile'),
      ]);
    }

    return candidates;
  }

  List<String> selectPayers(List<Person> group, int numPayers, [Random? random]) {
    if (numPayers < 1) {
      throw ArgumentError('Number of payers must be at least 1');
    }
    if (group.length < 2) {
      throw ArgumentError('Group must have at least 2 people');
    }
    if (numPayers > group.length) {
      throw ArgumentError('Number of payers cannot exceed number of people');
    }

    final rng = random ?? Random();
    final candidates = getCandidatePool(group);
    final selected = <String>{};
    final result = <String>[];

    // Ensure we have enough candidates
    while (selected.length < numPayers) {
      if (candidates.isEmpty) {
        // Add fallback if exhausted
        final fallback = 'the randomly selected person';
        if (!selected.contains(fallback) || selected.length < numPayers) {
          selected.add(fallback);
        } else {
          break;
        }
      } else {
        final idx = rng.nextInt(candidates.length);
        final char = candidates[idx];
        if (!selected.contains(char.text)) {
          selected.add(char.text);
          result.add(char.text);
        }
      }
    }

    // If result has fewer items (edge case), pad if needed
    while (result.length < numPayers && selected.length < numPayers) {
      // try to add any candidate not in selected
      for (final c in candidates) {
        if (!selected.contains(c.text)) {
          selected.add(c.text);
          result.add(c.text);
          if (result.length == numPayers) break;
        }
      }
      if (result.length == numPayers) break;
      // add generic
      selected.add('the lucky one');
      result.add('the lucky one');
    }

    return result.take(numPayers).toList();
  }
}
