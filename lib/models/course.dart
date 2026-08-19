class CourseDescriptor {
  const CourseDescriptor({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.levelLine,
    required this.eyebrow,
    required this.hero,
    required this.heroText,
    required this.searchPlaceholder,
    required this.labTitle,
    required this.labText,
    required this.labDisclaimer,
  });

  final String id;
  final String title;
  final String shortTitle;
  final String levelLine;
  final String eyebrow;
  final String hero;
  final String heroText;
  final String searchPlaceholder;
  final String labTitle;
  final String labText;
  final String labDisclaimer;
}

class CourseData {
  CourseData({
    required this.descriptor,
    required this.modules,
    required this.quizzes,
    required this.references,
    this.terminalCommands = const {},
    this.tickets = const [],
  });

  final CourseDescriptor descriptor;
  final List<Map<String, dynamic>> modules;
  final Map<String, List<Map<String, dynamic>>> quizzes;
  final List<Map<String, dynamic>> references;
  final Map<String, String> terminalCommands;
  final List<Map<String, dynamic>> tickets;

  List<Map<String, dynamic>> get lessons => [
        for (final module in modules)
          for (final lesson in (module['lessons'] as List<dynamic>? ?? const []))
            Map<String, dynamic>.from(lesson as Map),
      ];

  int get lessonCount => lessons.length;
  int get quizCount => quizzes.values.fold(0, (sum, items) => sum + items.length);
}

class SearchHit {
  const SearchHit({
    required this.courseId,
    required this.type,
    required this.title,
    required this.subtitle,
    this.lessonId,
  });

  final String courseId;
  final String type;
  final String title;
  final String subtitle;
  final String? lessonId;
}
