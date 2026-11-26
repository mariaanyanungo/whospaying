class Characteristic {
  final String text;
  final bool requiresMale;
  final bool requiresFemale;

  const Characteristic({
    required this.text,
    this.requiresMale = false,
    this.requiresFemale = false,
  });
}
