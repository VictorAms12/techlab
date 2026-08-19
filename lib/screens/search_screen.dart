import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../data/course_repository.dart';
import '../models/course.dart';
import '../widgets/common.dart';
import 'course_screen.dart';
import 'lesson_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.repository, required this.state});
  final CourseRepository repository;
  final AppState state;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final controller = TextEditingController();
  List<SearchHit> hits = const [];

  void run(String value) => setState(() => hits = widget.repository.search(value));

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Kicker('Busca universal'),
            const SizedBox(height: 6),
            Text('Encontre qualquer assunto', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              onChanged: run,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Ex.: DNS, HashMap, TLB, ACID, polymorphism, BSOD...',
                suffixIcon: Padding(padding: EdgeInsets.all(12), child: Pill('Ctrl/Cmd + K')),
              ),
            ),
            const SizedBox(height: 14),
            if (controller.text.trim().length < 2)
              const EmptyHint('Digite pelo menos 2 caracteres. A busca percorre aulas, seções, comandos, referências, runbooks, tickets e o terminal.')
            else if (hits.isEmpty)
              const EmptyHint('Nenhum resultado encontrado.')
            else
              ...hits.map((hit) {
                final course = widget.repository.byId(hit.courseId);
                final accent = courseAccent(hit.courseId);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: accent.withOpacity(.14), child: Icon(courseIcon(hit.courseId), color: accent)),
                    title: Text(hit.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${hit.type} · ${hit.subtitle}', maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      if (hit.lessonId != null) {
                        final lesson = course.lessons.firstWhere((x) => x['id'].toString() == hit.lessonId);
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(course: course, lesson: lesson, state: widget.state)));
                      } else {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourseScreen(course: course, state: widget.state)));
                      }
                    },
                  ),
                );
              }),
          ],
        ),
      );
}
