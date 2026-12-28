// This standalone CLI reports completed verification counts to stdout.
// ignore_for_file: avoid_print
// A standalone matrix runner, independent of package:test's WASM loader.
import '../test/support/parts_checks.dart';

void main() {
  final abbreviations = checkAbbreviations();
  checkLongAbbreviations();
  final delimiters = checkDelimiters();
  checkReversedDelimiters();
  print('Passed $abbreviations abbreviation and $delimiters delimiter cases.');
}
