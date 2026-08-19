import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../models/course.dart';
import '../widgets/common.dart';
import '../labs/lab_router.dart';
import 'lesson_screen.dart';
import 'quiz_screen.dart';
import 'reference_screen.dart';

class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key, required this.course, required this.state, this.initialTab = 0});

  final CourseData course;
  final AppState state;
  final int initialTab;

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  late int tab = widget.initialTab;
  String curriculumFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final d = course.descriptor;
    final accent = courseAccent(d.id);
    final labels = ['Grade', 'Laboratório', 'Cheatsheets', 'Quizzes', 'Progresso'];
    final icons = [Icons.menu_book_rounded, Icons.science_rounded, Icons.receipt_long_rounded, Icons.quiz_rounded, Icons.insights_rounded];

    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(d.shortTitle, style: const TextStyle(fontWeight: FontWeight.w900)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(child: Pill('${widget.state.completedFor(d.id)}/${course.lessonCount} aulas')),
              ),
            ],
          ),
          body: Column(
            children: [
              Container(
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: List.generate(labels.length, (i) {
                      final selected = tab == i;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: selected
                            ? FilledButton.icon(onPressed: () => setState(() => tab = i), icon: Icon(icons[i], size: 18), label: Text(labels[i]))
                            : OutlinedButton.icon(onPressed: () => setState(() => tab = i), icon: Icon(icons[i], size: 18), label: Text(labels[i])),
                      );
                    }),
                  ),
                ),
              ),
              Expanded(
                child: switch (tab) {
                  0 => _Curriculum(course: course, state: widget.state, accent: accent, filter: curriculumFilter, onFilter: (value) => setState(() => curriculumFilter = value), onOpenLab: () => setState(() => tab = 1), onOpenQuiz: () => setState(() => tab = 3)),
                  1 => CourseLabRouter(course: course, state: widget.state),
                  2 => ReferenceScreen(course: course),
                  3 => QuizScreen(course: course, state: widget.state),
                  _ => _CourseProgress(course: course, state: widget.state, accent: accent),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Curriculum extends StatelessWidget {
  const _Curriculum({required this.course, required this.state, required this.accent, required this.filter, required this.onFilter, required this.onOpenLab, required this.onOpenQuiz});
  final CourseData course;
  final AppState state;
  final Color accent;
  final String filter;
  final ValueChanged<String> onFilter;
  final VoidCallback onOpenLab;
  final VoidCallback onOpenQuiz;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SectionCard(
            padding: const EdgeInsets.all(22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: accent.withOpacity(.14), borderRadius: BorderRadius.circular(16)),
                  child: Icon(courseIcon(course.descriptor.id), color: accent, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Kicker(course.descriptor.eyebrow),
                  const SizedBox(height: 5),
                  Text(course.descriptor.hero, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                ])),
              ]),
              const SizedBox(height: 14),
              Text(course.descriptor.heroText, style: const TextStyle(height: 1.55)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                Pill('${course.lessonCount} aulas', icon: Icons.menu_book_rounded),
                Pill('${course.quizCount} questões', icon: Icons.quiz_rounded),
                Pill('${course.references.length} referências', icon: Icons.receipt_long_rounded),
                Pill(course.descriptor.levelLine, icon: Icons.stairs_rounded),
              ]),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: onOpenLab, icon: const Icon(Icons.play_circle_rounded), label: Text(course.descriptor.labTitle)),
            ]),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              FilterChip(label: const Text('Tudo'), selected: filter == 'all', onSelected: (_) => onFilter('all')),
              const SizedBox(width: 7),
              FilterChip(label: const Text('Teoria Profunda'), selected: filter == 'theory', onSelected: (_) => onFilter('theory')),
              const SizedBox(width: 7),
              FilterChip(label: const Text('Comandos CLI'), selected: filter == 'cli', onSelected: (_) => onFilter('cli')),
              const SizedBox(width: 7),
              FilterChip(label: const Text('Casos Reais / Labs'), selected: filter == 'cases', onSelected: (_) => onFilter('cases')),
              const SizedBox(width: 7),
              ActionChip(avatar: const Icon(Icons.quiz_rounded, size: 16), label: const Text('Quizzes'), onPressed: onOpenQuiz),
            ]),
          ),
          const SizedBox(height: 12),
          ...course.modules.map((module) => _ModuleCard(course: course, module: module, state: state, accent: accent, filter: filter)),
          const SizedBox(height: 30),
        ],
      );
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.course, required this.module, required this.state, required this.accent, required this.filter});
  final CourseData course;
  final Map<String, dynamic> module;
  final AppState state;
  final Color accent;
  final String filter;

  @override
  Widget build(BuildContext context) {
    final allLessons = (module['lessons'] as List<dynamic>).cast<Map>();
    final lessons = allLessons.where((lesson) {
      if (filter == 'cli') return (lesson['commands'] as List<dynamic>? ?? const []).isNotEmpty;
      if (filter == 'cases') return lesson['lab'] is Map || (lesson['alerts'] as List<dynamic>? ?? const []).isNotEmpty;
      return true;
    }).toList();
    final done = lessons.where((lesson) => state.statusFor(course.descriptor.id, lesson['id'].toString()) == 'completed').length;
    final pct = allLessons.isEmpty ? 0.0 : allLessons.where((lesson) => state.statusFor(course.descriptor.id, lesson['id'].toString()) == 'completed').length / allLessons.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SectionCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
          title: Text(module['title']?.toString() ?? module['level']?.toString() ?? 'Módulo', style: const TextStyle(fontWeight: FontWeight.w900)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if ((module['summary']?.toString() ?? '').isNotEmpty) Text(module['summary'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 7),
              Row(children: [Expanded(child: LinearProgressIndicator(value: pct, minHeight: 6, borderRadius: BorderRadius.circular(99))), const SizedBox(width: 10), Text('$done/${lessons.length}', style: TextStyle(fontWeight: FontWeight.w900, color: accent))]),
            ]),
          ),
          children: [
            for (final rawLesson in lessons)
              _LessonTile(course: course, lesson: Map<String, dynamic>.from(rawLesson), state: state, accent: accent),
          ],
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.course, required this.lesson, required this.state, required this.accent});
  final CourseData course;
  final Map<String, dynamic> lesson;
  final AppState state;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final status = state.statusFor(course.descriptor.id, lesson['id'].toString());
    final icon = status == 'completed' ? Icons.check_circle_rounded : status == 'in_progress' ? Icons.play_circle_fill_rounded : Icons.radio_button_unchecked_rounded;
    final color = status == 'completed' ? Colors.green : status == 'in_progress' ? accent : Colors.grey;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(icon, color: color),
      title: Text('${lesson['id']} · ${lesson['title']}', style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text('${lesson['difficulty']} · ${lesson['minutes']} min · ${((lesson['tags'] as List<dynamic>? ?? const [])).take(3).join(' · ')}'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        state.startLesson(course.descriptor.id, lesson['id'].toString());
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(course: course, lesson: lesson, state: state)));
      },
    );
  }
}

class _CourseProgress extends StatelessWidget {
  const _CourseProgress({required this.course, required this.state, required this.accent});
  final CourseData course;
  final AppState state;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final done = state.completedFor(course.descriptor.id);
    final pct = course.lessonCount == 0 ? 0.0 : done / course.lessonCount;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Kicker('Progresso da trilha'),
            const SizedBox(height: 8),
            Text(course.descriptor.shortTitle, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            LinearProgressIndicator(value: pct, minHeight: 12, borderRadius: BorderRadius.circular(99)),
            const SizedBox(height: 8),
            Text('$done de ${course.lessonCount} aulas · ${(pct * 100).round()}%', style: TextStyle(color: accent, fontWeight: FontWeight.w900)),
          ]),
        ),
        const SizedBox(height: 14),
        ...course.modules.map((module) {
          final id = module['id'].toString();
          final lessons = (module['lessons'] as List<dynamic>).cast<Map>();
          final moduleDone = lessons.where((l) => state.statusFor(course.descriptor.id, l['id'].toString()) == 'completed').length;
          final score = state.quizScoreFor(course.descriptor.id, id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SectionCard(
              child: Row(children: [
                CircleAvatar(backgroundColor: accent.withOpacity(.14), child: Text(module['level']?.toString() ?? id, style: TextStyle(color: accent, fontWeight: FontWeight.w900))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(module['title']?.toString() ?? id, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('$moduleDone/${lessons.length} aulas · Quiz: ${score == null ? '—' : '$score%'}'),
                ])),
              ]),
            ),
          );
        }),
      ],
    );
  }
}
