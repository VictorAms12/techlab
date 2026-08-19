import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../data/course_repository.dart';
import '../widgets/common.dart';
import 'course_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repository, required this.state});
  final CourseRepository repository;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final totalDone = repository.courses.fold(0, (sum, course) => sum + state.completedFor(course.descriptor.id));
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionCard(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth > 760;
              final text = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Kicker('Tecnologia · prática · carreira'),
                  const SizedBox(height: 8),
                  Text('TechLab Academy', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text(
                    'Uma academia única para estudar Suporte de TI, Arquitetura de Computadores, Banco de Dados, Java POO e Estruturas de Dados sem perder os laboratórios e o conteúdo das plataformas originais.',
                    style: TextStyle(height: 1.6),
                  ),
                  const SizedBox(height: 16),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    const Pill('5 Masterclasses', icon: Icons.school_rounded),
                    Pill('${repository.totalLessons} aulas', icon: Icons.menu_book_rounded),
                    Pill('${repository.totalQuizQuestions} questões', icon: Icons.quiz_rounded),
                    const Pill('18 laboratórios', icon: Icons.science_rounded),
                  ]),
                ],
              );
              if (!wide) return text;
              return Row(children: [Expanded(flex: 3, child: text), const SizedBox(width: 24), Expanded(child: _ProgressOrb(done: totalDone, total: repository.totalLessons))]);
            }),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth >= 1000 ? 4 : constraints.maxWidth >= 600 ? 2 : 1;
            final cards = [
              MetricCard(icon: Icons.bolt_rounded, value: '${state.xp}', label: 'XP acumulado'),
              MetricCard(icon: Icons.local_fire_department_rounded, value: '${state.streak} dias', label: 'Sequência diária'),
              MetricCard(icon: Icons.task_alt_rounded, value: '$totalDone/${repository.totalLessons}', label: 'Aulas concluídas'),
              MetricCard(icon: Icons.library_books_rounded, value: '${repository.totalReferences}', label: 'Referências rápidas'),
            ];
            return GridView.count(
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: cols == 1 ? 4.0 : 2.3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: cards,
            );
          }),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: Text('Continue por uma trilha', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
            const Pill('Ctrl/Cmd + K para buscar'),
          ]),
          const SizedBox(height: 12),
          ...repository.courses.map((course) {
            final done = state.completedFor(course.descriptor.id);
            final accent = courseAccent(course.descriptor.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  leading: CircleAvatar(backgroundColor: accent.withOpacity(.14), child: Icon(courseIcon(course.descriptor.id), color: accent)),
                  title: Text(course.descriptor.shortTitle, style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${course.descriptor.levelLine} · $done/${course.lessonCount} aulas concluídas'),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourseScreen(course: course, state: state))),
                ),
              ),
            );
          }),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ProgressOrb extends StatelessWidget {
  const _ProgressOrb({required this.done, required this.total});
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : done / total;
    return Center(
      child: SizedBox(
        width: 150,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(width: 140, height: 140, child: CircularProgressIndicator(value: pct, strokeWidth: 12, backgroundColor: Theme.of(context).dividerColor)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${(pct * 100).round()}%', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
              const Text('progresso global', style: TextStyle(fontSize: 11)),
            ]),
          ],
        ),
      ),
    );
  }
}
