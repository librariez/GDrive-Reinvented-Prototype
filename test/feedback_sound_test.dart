import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('feedback sound assets are bundled', () async {
    final chime = await rootBundle.load('lib/assets/chime.mp3');
    final error = await rootBundle.load('lib/assets/error.mp3');

    expect(chime.lengthInBytes, greaterThan(0));
    expect(error.lengthInBytes, greaterThan(0));
  });
}
