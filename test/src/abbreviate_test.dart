import 'package:strings/strings.dart';
import 'package:test/test.dart';

void main() {
  const text = 'abcdefghijklmno';

  test('Strings.abbreviate uses the offset', () {
    expect(Strings.abbreviate(text, 10, offset: 5), '...fghi...');
    expect(Strings.abbreviate(text, 10, offset: 12), '...ijklmno');
    expect(Strings.abbreviate(text, 10, offset: 2), 'abcdefg...');
  });

  test('the result never exceeds maxWidth', () {
    for (var width = 0; width <= text.length; width++) {
      for (var offset = 0; offset <= text.length; offset++) {
        expect(
          Strings.abbreviate(text, width, offset: offset).length,
          width,
          reason: 'width $width offset $offset',
        );
      }
    }
  });
}
