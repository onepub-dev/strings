# Parts

## Processing parts of a String

Use these methods to take, split, mask, count or join text.

The search-based methods below use case-sensitive, literal UTF-16 matching without Unicode normalization. A partial surrogate pair or grapheme can match or split part of a character, as with Dart's native string search methods.

### countMatches

```dart
static int countMatches(String? string, String? search)
```

Counts non-overlapping, case-sensitive literal matches. Null or empty input or search text returns zero. Matching uses UTF-16 code units without Unicode normalization.

```dart
Strings.countMatches('aaaaa', 'aa');
-> 2
'aaaaa'.countMatches('aa');
-> 2
Strings.countMatches(null, 'a');
-> 0
```

### substringAfter

```dart
static String substringAfter(String? string, String? separator)
```

Returns text after the first separator. Null input is `''`; a null, empty or missing separator returns `''`. Also available as a `String` extension.

```dart
Strings.substringAfter('a=b=c', '=');
-> 'b=c'
```

### substringAfterLast

```dart
static String substringAfterLast(String? string, String? separator)
```

Returns text after the last separator. Null input is `''`; a null, empty or missing separator returns `''`. Also available as a `String` extension.

```dart
'a=b=c'.substringAfterLast('=');
-> 'c'
```

### substringBeforeLast

```dart
static String substringBeforeLast(String? string, String? separator)
```

Returns text before the last separator. Null input is `''`; a null, empty or missing separator returns the original input. Also available as a `String` extension.

```dart
'a=b=c'.substringBeforeLast('=');
-> 'a=b'
```

### removePrefix

```dart
static String removePrefix(String? string, String? prefix)
```

Removes one matching prefix. Null input becomes `''`; a null, empty or unmatched prefix leaves the input unchanged. Also available as a `String` extension.

```dart
Strings.removePrefix('pre-prefix', 'pre-');
-> 'prefix'
```

### removeSuffix

```dart
static String removeSuffix(String? string, String? suffix)
```

Removes one matching suffix. Null input becomes `''`; a null, empty or unmatched suffix leaves the input unchanged. Also available as a `String` extension.

```dart
'report.txt'.removeSuffix('.txt');
-> 'report'
```

### partition

```dart
static List<String> partition(String? string, String? separator)
```

Splits at the first separator, returning the text before it, the separator, and the text after it. Null input is `''`. A null, empty or absent separator returns `[text, '', '']`. Also available as a `String` extension.

```dart
Strings.partition('key=value=rest', '=');
-> ['key', '=', 'value=rest']
```

### lastPartition

```dart
static List<String> lastPartition(String? string, String? separator)
```

Splits at the last separator into the same three parts. Null input is `''`. A null, empty or absent separator returns `['', '', text]`. Also available as a `String` extension.

```dart
'archive.tar.gz'.lastPartition('.');
-> ['archive.tar', '.', 'gz']
```

Joining the three strings returned by either partition method always reconstructs the input.

### abbreviate

```dart
 static String abbreviate(String? string, int maxWidth, {int offset = 0})
```

`abbreviate` shortens a long string and adds `...` at the end.

```dart
Strings.abbreviate('A long Sentence', 9);
-> A long...
```

`maxWidth` includes the three dots in the result.

Both the static and extension methods honor the `offset` argument. Offsets up to four (including negative values) use a prefix and trailing ellipsis. For widths of seven or more, a middle offset can produce two ellipses and an offset near or beyond the end can retain the suffix. Widths four through six use a trailing ellipsis.

Widths below four truncate without an ellipsis. Non-positive widths return an empty string. Widths and offsets count UTF-16 code units, as in Dart's `String.substring`; a boundary may split a grapheme or surrogate pair.

```dart
Strings.abbreviate('abcdefghijklmno', 10, offset: 5);
-> ...fghi...
'abcdefghijklmno'.abbreviate(10, offset: 12);
-> ...ijklmno
```

If the string fits within `maxWidth`, it is returned unchanged.

Null input returns `''`.

<pre class="language-dart"><code class="lang-dart"><strong>Strings.abbreviate(null, 9);
</strong><strong>-> ''
</strong></code></pre>

#### Extension

The `abbreviate` method is available as an extension method on the String class.

```dart
'abcdef'.abbreviate(5);
-> 'ab...'
```

### hidePart

```dart
static String hidePart(String? string,
      {int start = 0, int? end, String replaceWith = '*'})
```

`hidePart` replaces a section of the string with a chosen replacement.

For example, you can mask part of a token or password before displaying it.

Set `start` (included) and `end` (excluded) to choose the section. `start` defaults to 0, and `end` defaults to the end of the string. Positions count visible characters (grapheme clusters), so a multi-code-point emoji stays together.

By default the replacement string is `*`, but you can modify it with `replaceWith`. This can be any string.

```dart
Strings.hidePart('my password', start: 3, replaceWith: '#');
-> 'my ########'
```

`hidePart` is a `Strings` static method; there is no `String` extension for it.

### join

```dart
  static String join(List<Object?>? list,
      {String separator = '', bool excludeEmpty = false})
```

`join` converts each item to text and combines them with `separator` between items.

Null input returns `''`.

A null item contributes an empty string but still occupies a place in the list.

```dart
Strings.join(['a', 'b', null, 'c'], separator: ',');
-> 'a,b,,c';
```

With `excludeEmpty: true`, null, empty and whitespace-only string elements are omitted before joining. The default is `false`.

```dart
Strings.join(['a', '', null, 'b'], separator: ',', excludeEmpty: true);
-> 'a,b'
```

### left

```dart
  static String left(String? string, int take, {Pad pad = Pad.none})
```

`left` takes the first `take` UTF-16 code units of a string.

<pre class="language-dart"><code class="lang-dart"><strong>Strings.left('one', 1);
</strong><strong> -> 'o'
</strong></code></pre>

If the string is shorter than `take`, you can add spaces on either side.

```dart
Strings.left('one', 4, pad: Pad.left);
-> ' one'
Strings.left('one', 4, pad: Pad.right);
-> 'one '
```

By default, `Pad.none` adds no spaces.

```dart
Strings.left('one', 4);
-> 'one'
```

Null input is treated as `''`.

```dart
Strings.left(null, 4, pad: Pad.left);
-> '    '
```

#### extension

`left` is also available as a `String` extension.

```dart
'hello world'.left(5);
-> hello
```

### right

```dart
  static String right(String? string, int take, {Pad pad = Pad.none})
```

`right` takes the last `take` UTF-16 code units of a string.

<pre class="language-dart"><code class="lang-dart"><strong>Strings.right('one', 1);
</strong><strong> -> 'e'
</strong></code></pre>

If the string is shorter than `take`, you can add spaces on either side.

```dart
Strings.right('one', 4, pad: Pad.left);
-> ' one'
Strings.right('one', 4, pad: Pad.right);
-> 'one '
```

By default, `Pad.none` adds no spaces.

```dart
Strings.right('one', 4);
-> 'one'
```

Null input is treated as `''`.

```dart
Strings.right(null, 4, pad: Pad.left);
-> '    '
```

#### extension

`right` is also available as a `String` extension.

```dart
'hello world'.right(5);
-> world
```

### Pad

`Pad` is an exported enum with values `left`, `right` and `none`. It controls where `left` and `right` add spaces when the input is shorter than the requested length. Those methods count UTF-16 code units, like Dart's `String.substring`.

### within

```dart
static String within(String string, String left, String right)
```

Returns the text after the entire first left delimiter and before the last right delimiter. Matching is literal and case-sensitive, using UTF-16 code units. Empty left and right delimiters denote the start and end respectively. Adjacent delimiters return an empty string. Missing, overlapping or reversed delimiters throw `ArgumentError`. All arguments must be non-null.

```dart
Strings.within('<AnInstance>', '<', '>');
-> 'AnInstance'
```

### upTo

```dart
static String upTo(String string, String delimiter)
```

Returns text before the first delimiter, or the entire input if it is absent. Both arguments must be non-null.

```dart
Strings.upTo('name=value', '=');
-> 'name'
```
