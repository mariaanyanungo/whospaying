/// One trait the trained model scored for an occasion (or a generic fallback trait).
class TraitEntry {
  const TraitEntry({
    required this.id,
    required this.category,
    required this.score,
    this.anyPhrase,
    this.femalePhrase,
    this.malePhrase,
    this.source,
    this.always = false,
  });

  final String id;
  final String category;
  final double score;
  final String? anyPhrase;
  final String? femalePhrase;
  final String? malePhrase;
  final String? source;

  /// True for generic traits that always match someone (tallest, arrived first...).
  final bool always;

  factory TraitEntry.fromJson(Map<String, dynamic> json) => TraitEntry(
        id: json['id'] as String,
        category: json['category'] as String,
        score: (json['score'] as num).toDouble(),
        anyPhrase: json['any'] as String?,
        femalePhrase: json['female'] as String?,
        malePhrase: json['male'] as String?,
        source: json['source'] as String?,
      );

  factory TraitEntry.generic(Map<String, dynamic> json) => TraitEntry(
        id: json['id'] as String,
        category: 'sup_${json['id']}',
        score: 0.25,
        anyPhrase: json['any'] as String?,
        always: true,
      );
}

/// Everything exported by the notebook: traits per occasion + generic fallbacks.
class TraitBank {
  TraitBank({required this.occasions, required this.generic});

  final Map<String, List<TraitEntry>> occasions;
  final List<TraitEntry> generic;

  List<TraitEntry> entriesFor(String occasion) => occasions[occasion] ?? const [];

  factory TraitBank.fromJson(Map<String, dynamic> json) {
    final occasionsJson = json['occasions'] as Map<String, dynamic>;
    final occasions = occasionsJson.map<String, List<TraitEntry>>(
      (name, list) => MapEntry<String, List<TraitEntry>>(
        name,
        (list as List)
            .map((e) => TraitEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    final generic = (json['generic'] as List)
        .map((e) => TraitEntry.generic(e as Map<String, dynamic>))
        .toList();
    return TraitBank(occasions: occasions, generic: generic);
  }
}