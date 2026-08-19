import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('content manifest preserves all five masterclasses', () {
    final file = File('assets/data/content_manifest.json');
    expect(file.existsSync(), isTrue);
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final courses = data['courses'] as List<dynamic>;
    expect(courses.length, 5);
  });
}
