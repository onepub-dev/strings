import 'package:strings/strings.dart';
import 'package:test/test.dart';

void main() {
  test('within skips the whole left delimiter', () {
    expect(Strings.within('{{name}}', '{{', '}}'), 'name');
    expect(Strings.within('a <!-- b --> c', '<!--', '-->'), ' b ');
    expect(Strings.within('(a(b)c)', '(', ')'), 'a(b)c');
  });
}
