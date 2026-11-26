/// A characteristic produced for one payer.
class GeneratedCharacteristic {
  const GeneratedCharacteristic({
    required this.text,
    required this.alwaysApplies,
    required this.relevance,
    this.fallback,
    this.source,
  });

  final String text;
  final bool alwaysApplies;
  final double relevance;

  /// Use this instead if nobody in the group matches [text].
  final String? fallback;

  /// Title of the document that supports this trait for the occasion.
  final String? source;
}