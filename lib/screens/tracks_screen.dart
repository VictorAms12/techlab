import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../data/course_repository.dart';
import '../models/course.dart';
import '../widgets/common.dart';
import 'course_screen.dart';

class TracksScreen extends StatelessWidget {
  const TracksScreen({super.key, required this.repository, required this.state});
  final CourseRepository repository;
  final AppState state;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Kicker('Academia completa'),
            const SizedBox(height: 6),
            Text('Todas as Masterclasses', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('Cinco trilhas independentes, um único progresso e a mesma experiência no mobile e no desktop.'),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 1200 ? 3 : constraints.maxWidth >= 720 ? 2 : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: cols == 1 ? 1.75 : 1.25,
                  ),
                  itemCount: repository.courses.length,
                  itemBuilder: (_, i) => _CourseCard(course: repository.courses[i], state: state),
                );
              },
            ),
          ],
        ),
      );
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.state});
  final CourseData course;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final done = state.completedFor(course.descriptor.id);
    final pct = course.lessonCount == 0 ? 0.0 : done / course.lessonCount;
    final accent = courseAccent(course.descriptor.id);
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CourseScreen(course: course, state: state),
      )),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: accent.withOpacity(.14), borderRadius: BorderRadius.circular(15)),
                child: Icon(courseIcon(course.descriptor.id), color: accent),
              ),
              const Spacer(),
              Pill(course.descriptor.levelLine),
            ]),
            const SizedBox(height: 16),
            Text(course.descriptor.shortTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Expanded(child: Text(course.descriptor.hero, maxLines: 4, overflow: TextOverflow.ellipsis)),
            const SizedBox(height: 14),
            Row(children: [
              Text('$done/${course.lessonCount} aulas', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              const Spacer(),
              Text('${(pct * 100).round()}%', style: TextStyle(fontWeight: FontWeight.w900, color: accent)),
            ]),
            const SizedBox(height: 7),
            LinearProgressIndicator(value: pct, minHeight: 8, borderRadius: BorderRadius.circular(99)),
          ],
        ),
      ),
    );
  }
}
