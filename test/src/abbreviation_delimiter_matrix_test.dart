import 'package:test/test.dart';

import '../support/parts_checks.dart';

void main() {
  test(
    'both abbreviation entry points agree with the bounded oracle',
    checkAbbreviations,
  );
  test(
    'abbreviation preserves exact middle and suffix on long strings',
    checkLongAbbreviations,
  );
  test(
    'within uses literal outermost, complete, non-overlapping delimiters',
    checkDelimiters,
  );
  test(
    'within error distinguishes reversed or overlapping delimiters',
    checkReversedDelimiters,
  );
}
