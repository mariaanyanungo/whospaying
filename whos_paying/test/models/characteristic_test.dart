import 'package:flutter_test/flutter_test.dart';
import 'package:whos_paying/models/characteristic.dart';

void main() {
  group('Characteristic', () {
    test('creates characteristic with text', () {
      const char = Characteristic(text: 'the tallest person');
      expect(char.text, 'the tallest person');
    });

    test('gender requirements default to false', () {
      const char = Characteristic(text: 'test');
      expect(char.requiresMale, false);
      expect(char.requiresFemale, false);
    });
  });
}
