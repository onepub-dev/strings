import 'package:strings/strings.dart';

/// Independent slice-based oracle. Width and offset are UTF-16 indices, as
/// with Dart String.substring. The documented short-width behavior applies
/// when truncation is needed; use only one ellipsis when two won't fit.
String abbreviationOracle(String? input, int width, int offset) {
  if (input == null || width <= 0) {
    return '';
  }
  final units = input.codeUnits;
  if (units.length <= width) {
    return input;
  }
  if (width < 4) {
    return String.fromCharCodes(units.take(width));
  }

  final payloadWidth = width - 3;
  final latestStart = units.length - payloadWidth;
  final start = offset > latestStart ? latestStart : offset;
  if (start <= 4 || width < 7) {
    return '${String.fromCharCodes(units.take(payloadWidth))}...';
  }
  if (start == latestStart) {
    return '...${String.fromCharCodes(units.skip(start))}';
  }
  return '...${String.fromCharCodes(units.skip(start).take(width - 6))}...';
}

/// Scan matches independently (including overlapping matches) rather than
/// implementing the production indexOf/lastIndexOf algorithm.
String? boundedOracle(String input, String left, String right) {
  final matchesLeft = <int>[];
  final matchesRight = <int>[];
  for (var i = 0; i <= input.length; i++) {
    if (i + left.length <= input.length &&
        input.substring(i, i + left.length) == left) {
      matchesLeft.add(i);
    }
    if (i + right.length <= input.length &&
        input.substring(i, i + right.length) == right) {
      matchesRight.add(i);
    }
  }
  if (matchesLeft.isEmpty || matchesRight.isEmpty) {
    return null;
  }
  final start = matchesLeft.first + left.length;
  final end = matchesRight.last;
  return start > end ? null : input.substring(start, end);
}

// This is an assertion helper, so the condition is naturally positional.
// ignore: avoid_positional_boolean_parameters
void require(bool condition, String detail) {
  if (!condition) {
    throw StateError('Verification failed: $detail');
  }
}

int checkAbbreviations() {
  final inputs = <String?>[
    null,
    '',
    for (var length = 1; length <= 32; length++)
      String.fromCharCodes(List.generate(length, (i) => 65 + i % 26)),
    '🐬 dolphin 😀',
    'é e\u0301 👨‍👩‍👧‍👦 suffix',
    'العربية',
    'a\n\tb\u0000c',
  ];
  var cases = 0;
  for (final input in inputs) {
    final length = input?.length ?? 0;
    final offsets = <int>{
      -9007199254740991,
      -100,
      for (var offset = -2; offset <= length + 2; offset++) offset,
      100,
      9007199254740991,
    };
    for (var width = -2; width <= length + 2; width++) {
      for (final offset in offsets) {
        final expected = abbreviationOracle(input, width, offset);
        final actual = Strings.abbreviate(input, width, offset: offset);
        require(
          actual == expected,
          'static length=$length width=$width offset=$offset',
        );
        require(actual.length <= (width < 0 ? 0 : width), 'maximum width');
        cases++;
        if (input != null) {
          require(
            input.abbreviate(width, offset: offset) == expected,
            'extension length=$length width=$width offset=$offset',
          );
          cases++;
        }
      }
    }
  }
  return cases;
}

void checkLongAbbreviations() {
  final text = '${'a' * 100000}bcd${'e' * 100000}';
  require(
    Strings.abbreviate(text, 9, offset: 100000) == '...bcd...',
    'long middle',
  );
  require(
    Strings.abbreviate(text, 9, offset: text.length) == '...eeeeee',
    'long suffix',
  );
  require(text.abbreviate(9, offset: 100000) == '...bcd...', 'long extension');
}

int checkDelimiters() {
  final inputs = <String>[
    '',
    'a',
    'aa',
    'aba',
    '(a(b)c)',
    '{{name}}',
    'a <!-- b --> c',
    'abc--abc--abc',
    '🎉hello🎉',
    'é e\u0301 é',
    'a\u0000b\nc',
    for (var length = 1; length <= 6; length++)
      for (var mask = 0; mask < 1 << length; mask++)
        List.generate(length, (i) => (mask & (1 << i)) == 0 ? 'a' : 'b').join(),
  ];
  final delimiters = <String>[
    '',
    'a',
    'b',
    'aa',
    'ab',
    'ba',
    'bb',
    'aaa',
    '(',
    ')',
    '{{',
    '}}',
    '<!--',
    '-->',
    '--',
    '🎉',
    'é',
    'e\u0301',
    '\u0000',
    '\n',
  ];
  var cases = 0;
  for (final input in inputs) {
    for (final left in delimiters) {
      for (final right in delimiters) {
        final expected = boundedOracle(input, left, right);
        String? actual;
        try {
          actual = Strings.within(input, left, right);
        }
        // The public contract deliberately throws ArgumentError for bad bounds.
        // Check the public diagnostic for invalid bounding delimiters.
        // ignore: avoid_catching_errors
        on ArgumentError {
          require(
            expected == null,
            'unexpected ArgumentError: $input / $left / $right',
          );
        }
        require(actual == expected, 'within: $input / $left / $right');
        cases++;
      }
    }
  }
  return cases;
}

void checkReversedDelimiters() {
  for (final (input, left, right) in [
    ('>hello<', '<', '>'),
    ('aba', 'ab', 'ba'),
    ('x', 'x', 'x'),
  ]) {
    try {
      Strings.within(input, left, right);
      throw StateError('Expected ArgumentError for $input');
    }
    // Check the public diagnostic for invalid bounding delimiters.
    // ignore: avoid_catching_errors
    on ArgumentError catch (error) {
      require(
        error.message == 'The bounding delimiters overlap or are reversed',
        'wrong error for $input: ${error.message}',
      );
    }
  }
}
