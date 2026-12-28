// This standalone CLI benchmark reports measured timings to stdout.
// ignore_for_file: avoid_print
// Run the same executable on the contributor baseline and revised tree.
import 'package:strings/strings.dart';

var checksum = 0;

void measure(String name, int iterations, String Function(int) operation) {
  for (var i = 0; i < iterations ~/ 4; i++) {
    checksum += consume(operation(i));
  }
  final samples = <double>[];
  for (var sample = 0; sample < 7; sample++) {
    final watch = Stopwatch()..start();
    var result = 0;
    for (var i = 0; i < iterations; i++) {
      result += consume(operation(i));
    }
    watch.stop();
    checksum += result;
    samples.add(watch.elapsedMicroseconds * 1000 / iterations);
  }
  samples.sort();
  print('$name: ${samples[3].toStringAsFixed(1)} ns/op');
}

int consume(String value) =>
    value.isEmpty ? 0 : value.length + value.codeUnitAt(value.length ~/ 2);

void main() {
  final small = List.generate(32, (i) => 'A moderately long string $i.');
  final large = List.generate(16, (i) => '<!-- ${'abcdefg$i' * 16384} -->');
  measure(
    'abbreviate prefix',
    1000000,
    (i) => Strings.abbreviate(small[i % 32], 9 + i % 2),
  );
  measure(
    'abbreviate middle',
    1000000,
    (i) => Strings.abbreviate(small[i % 32], 12, offset: 7 + i % 5),
  );
  measure(
    'abbreviate suffix',
    1000000,
    (i) => Strings.abbreviate(small[i % 32], 12, offset: 100),
  );
  measure(
    'abbreviate long middle',
    5000,
    (i) => Strings.abbreviate(large[i % 16], 24, offset: 1024 + i % 100),
  );
  measure(
    'within small',
    1000000,
    (i) => Strings.within('[${small[i % 32]}]', '[', ']'),
  );
  measure(
    'within long',
    5000,
    (i) => Strings.within(large[i % 16], '<!--', '-->'),
  );
  measure('within absent left', 500, (i) {
    try {
      return Strings.within(large[i % 16], 'missing', 'also-missing');
    }
    // This deliberately benchmarks the invalid-delimiter error path.
    // ignore: avoid_catching_errors
    on ArgumentError {
      return '';
    }
  });
  print('Checksum: $checksum');
}
