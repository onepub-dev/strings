
import 'package:characters/characters.dart';

import '../strings.dart';

/// Control the padding on functions that allow the result
/// to be padded.
enum Pad {
  /// Add the padding to the left of the String
  left,

  /// Add the padding to the right of the String
  right,

  /// Do not pad the String.
  none
}

class Part {
  /// Counts non-overlapping literal matches, with null/empty arguments as zero.
  static int countMatches(String? string, String? search) {
    if (string == null || search == null || search.isEmpty) {
      return 0;
    }
    var count = 0;
    var start = 0;
    while (start <= string.length - search.length) {
      final index = string.indexOf(search, start);
      if (index == -1) {
        break;
      }
      count++;
      start = index + search.length;
    }
    return count;
  }

  /// Returns text after the first nonempty literal separator, or empty.
  static String substringAfter(String? string, String? separator) {
    string ??= '';
    if (separator == null || separator.isEmpty) {
      return '';
    }
    final index = string.indexOf(separator);
    return index == -1 ? '' : string.substring(index + separator.length);
  }

  /// Returns text after the last nonempty literal separator, or empty.
  static String substringAfterLast(String? string, String? separator) {
    string ??= '';
    if (separator == null || separator.isEmpty) {
      return '';
    }
    final index = string.lastIndexOf(separator);
    return index == -1 ? '' : string.substring(index + separator.length);
  }

  /// Returns text before the last nonempty literal separator, or the input.
  static String substringBeforeLast(String? string, String? separator) {
    string ??= '';
    if (separator == null || separator.isEmpty) {
      return string;
    }
    final index = string.lastIndexOf(separator);
    return index == -1 ? string : string.substring(0, index);
  }

  /// Removes one literal [prefix], treating null input as empty.
  static String removePrefix(String? string, String? prefix) {
    string ??= '';
    if (prefix == null || prefix.isEmpty || !string.startsWith(prefix)) {
      return string;
    }
    return string.substring(prefix.length);
  }

  /// Removes one literal [suffix], treating null input as empty.
  static String removeSuffix(String? string, String? suffix) {
    string ??= '';
    if (suffix == null || suffix.isEmpty || !string.endsWith(suffix)) {
      return string;
    }
    return string.substring(0, string.length - suffix.length);
  }

  /// Splits around the first literal [separator], retaining the separator.
  static List<String> partition(String? string, String? separator) =>
      _partition(string, separator, last: false);

  /// Splits around the last literal [separator], retaining the separator.
  static List<String> lastPartition(String? string, String? separator) =>
      _partition(string, separator, last: true);

  static List<String> _partition(
    String? string,
    String? separator, {
    required bool last,
  }) {
    string ??= '';
    final index =
        separator == null || separator.isEmpty
            ? -1
            : last
            ? string.lastIndexOf(separator)
            : string.indexOf(separator);
    if (index == -1) {
      return last ? ['', '', string] : [string, '', ''];
    }
    return [
      string.substring(0, index),
      separator!,
      string.substring(index + separator.length),
    ];
  }

  /// Abbreviate using a leading, trailing or paired ellipsis.
  /// See the public Strings.abbreviate method for width and offset semantics.
  static String abbreviate(String? string, int maxWidth, {int offset = 0}) {
    if (string == null) {
      return '';
    }
    final length = string.length;
    if (length <= maxWidth) {
      return string;
    }
    if (maxWidth < 4) {
      return string.substring(0, maxWidth < 0 ? 0 : maxWidth);
    }

    const marker = '...';
    final payloadWidth = maxWidth - 3;
    final latestOffset = length - payloadWidth;
    if (offset > latestOffset) {
      offset = latestOffset;
    }
    if (offset <= 4 || maxWidth < 7) {
      return string.substring(0, payloadWidth) + marker;
    }
    if (offset < latestOffset) {
      // Only slice the retained characters, not the entire remaining input.
      return marker + string.substring(offset, offset + maxWidth - 6) + marker;
    }
    return marker + string.substring(latestOffset);
  }

  /// Hides part of a string by replace the characters between
  /// [start] (inclusive) and [end] exclusive.
  /// If start is not passed then it is defaults to 0.
  /// If end is it defaults to the end of the string.
  ///
  /// By default characters are replaced with '*' however you can
  /// choose an alternate character(s) by passing [replaceWith].
  static String hidePart(String? string,
      {int start = 0, int? end, String replaceWith = '*'}) {
    if (string == null) {
      return '';
    }
    end ??= string.length;

    final characters = Characters(string);
    final sb = StringBuffer();
    var pos = 0;

    for (final ch in characters) {
      if (pos >= start && pos < end) {
        sb.write(replaceWith);
      } else {
        sb.write(ch);
      }

      pos++;
    }
    return sb.toString();
  }

  /// Returns the joined elements of the [list].
  /// If the [list] is null then an empty String is returned.
  /// If any element in [list] is null it is treated as an empty string
  /// but still included in the list.
  /// If [excludeEmpty] is true then any empty elements are not included.
  ///
  /// Example:
  ///     print(join(null));
  ///     => ''
  ///
  ///     print(join([1, 2]));
  ///     => 12
  ///     print(join([1, 2], separator: ','));
  ///     => 1,2
  static String join(List<Object?>? list,
      {String separator = '', bool excludeEmpty = false}) {
    if (list == null) {
      return '';
    }

    if (excludeEmpty) {
      final nonEmptyElements = list.where((element) =>
          element != null &&
          ((element is! String) || Strings.isNotBlank(element)));
      return nonEmptyElements.map((element) => element ?? '').join(separator);
    }
    return list.map((element) => element ?? '').join(separator);
  }

  /// Returns the first [take] characters from [string]
  /// If [take] is longer than [string] then the result is padded
  /// according to [pad]
  static String left(String? string, int take, {Pad pad = Pad.none}) {
    string ??= '';

    final length = string.length;
    if (length >= take) {
      return string.substring(0, take);
    }

    final padLength = take - length;

    switch (pad) {
      case Pad.left:
        return "${' ' * padLength}$string";
      case Pad.right:
        return "$string${' ' * padLength}";
      case Pad.none:
        return string;
    }
  }

  /// Returns all characters from [string] starting at [take] inclusive.
  /// If [take] is outside the bounds of [string] then padding
  /// is applied according to [pad].
  static String right(String? string, int take, {Pad pad = Pad.none}) {
    string ??= '';

    final length = string.length;
    if (length >= take) {
      return string.substring(length - take);
    }

    final padLength = take - length;

    switch (pad) {
      case Pad.left:
        return "${' ' * padLength}$string";
      case Pad.right:
        return "$string${' ' * padLength}";
      case Pad.none:
        return string;
    }
  }

  /// Returns the string bounded by the left and right delimiters.
  /// Throws an exception if either of the delimiters are missing.
  /// If there are nested delimiters we return the outer most
  /// delimiters.
  static String within(String string, String left, String right) {
    final leftIndex = string.indexOf(left);
    if (leftIndex == -1) {
      throw ArgumentError('The left bounding character was missing');
    }

    final rightIndex = string.lastIndexOf(right);
    if (rightIndex == -1) {
      throw ArgumentError('The right bounding character was missing');
    }

    final start = leftIndex + left.length;
    if (start > rightIndex) {
      throw ArgumentError('The bounding delimiters overlap or are reversed');
    }
    return string.substring(start, rightIndex);
  }

  /// Returns the left most part of a string upto,
  /// but not including, the [delimiter]
  ///
  /// If there is no [delimiter] found then the entire string
  /// is returned.
  ///
  static String upTo(String string, String delimiter) {
    var index = string.indexOf(delimiter);
    if (index == -1) {
      index = string.length;
    }
    return string.substring(0, index);
  }
}
