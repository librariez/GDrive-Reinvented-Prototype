import 'package:flutter_test/flutter_test.dart';
import 'package:gdrive_reinvent/upload_picker/utils/filename_utils.dart';

void main() {
  test('returns same name when free', () {
    expect(generateUniqueName('a.jpg', ['b.jpg']), 'a.jpg');
  });
  test('adds (1) before extension', () {
    expect(generateUniqueName('Screenshot_213208.jpg', ['screenshot_213208.JPG']),
        'Screenshot_213208 (1).jpg');
  });
  test('skips taken numbers', () {
    expect(generateUniqueName('a.jpg', ['a.jpg', 'a (1).jpg']), 'a (2).jpg');
  });
  test('no double suffix', () {
    expect(generateUniqueName('a (1).jpg', ['a (1).jpg']), 'a (2).jpg');
  });
  test('no extension', () {
    expect(generateUniqueName('notes', ['notes']), 'notes (1)');
  });
}
