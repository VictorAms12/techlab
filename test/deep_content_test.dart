import 'package:flutter_test/flutter_test.dart';
import 'package:masterclass_academy/data/course_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 88 lessons expose the five-stage Learning Workspace v2', () async {
    final repository = await CourseRepository.load();
    expect(repository.totalLessons, 88);

    for (final course in repository.courses) {
      for (final lesson in course.lessons) {
        final deep = Map<String, dynamic>.from(lesson['deep'] as Map);
        expect(deep['version'], 2, reason: '${course.descriptor.id}/${lesson['id']}');
        final workspace = Map<String, dynamic>.from(deep['workspace'] as Map);
        expect(workspace.keys.toSet(), containsAll(<String>{'learn', 'understand', 'apply', 'diagnose', 'review'}), reason: '${course.descriptor.id}/${lesson['id']}');
        final learn = Map<String, dynamic>.from(workspace['learn'] as Map);
        expect((learn['theory'] as List).length, greaterThanOrEqualTo(3), reason: '${course.descriptor.id}/${lesson['id']}');
        final review = Map<String, dynamic>.from(workspace['review'] as Map);
        final challenge = Map<String, dynamic>.from(review['challenge'] as Map);
        expect(challenge['solution'] as List, isNotEmpty, reason: '${course.descriptor.id}/${lesson['id']}');
      }
    }
  });
}
