import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../data/course_repository.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.repository, required this.state});
  final CourseRepository repository;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final completed = repository.courses.fold(0, (sum, c) => sum + state.completedFor(c.descriptor.id));
    final passedQuizzes = state.quizScores.values.where((score) => score >= 70).length;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Kicker('Painel do aluno'),
          const SizedBox(height: 6),
          Text('Seu progresso na Academia', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth >= 900 ? 4 : constraints.maxWidth >= 560 ? 2 : 1;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: cols == 1 ? 4 : 2.2,
              children: [
                MetricCard(icon: Icons.bolt_rounded, value: '${state.xp}', label: 'XP acumulado'),
                MetricCard(icon: Icons.local_fire_department_rounded, value: '${state.streak}', label: 'Dias de sequência'),
                MetricCard(icon: Icons.task_alt_rounded, value: '$completed/${repository.totalLessons}', label: 'Aulas concluídas'),
                MetricCard(icon: Icons.workspace_premium_rounded, value: '$passedQuizzes', label: 'Quizzes ≥ 70%'),
              ],
            );
          }),
          const SizedBox(height: 18),
          SectionCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Kicker('Trilhas'),
              const SizedBox(height: 14),
              ...repository.courses.map((course) {
                final done = state.completedFor(course.descriptor.id);
                final pct = course.lessonCount == 0 ? 0.0 : done / course.lessonCount;
                final accent = courseAccent(course.descriptor.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(children: [
                    Row(children: [
                      Icon(courseIcon(course.descriptor.id), size: 18, color: accent),
                      const SizedBox(width: 8),
                      Expanded(child: Text(course.descriptor.shortTitle, style: const TextStyle(fontWeight: FontWeight.w900))),
                      Text('$done/${course.lessonCount} · ${(pct * 100).round()}%', style: TextStyle(color: accent, fontWeight: FontWeight.w900)),
                    ]),
                    const SizedBox(height: 7),
                    LinearProgressIndicator(value: pct, minHeight: 7, borderRadius: BorderRadius.circular(99)),
                  ]),
                );
              }),
            ]),
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Kicker('Conquistas'),
              const SizedBox(height: 12),
              _Achievement(name: 'Especialista N1', description: 'Concluir todas as aulas N1', unlocked: _moduleDone('it_ops', 'n1')),
              _Achievement(name: 'Mestre em Redes N2', description: 'Concluir todas as aulas N2', unlocked: _moduleDone('it_ops', 'n2')),
              _Achievement(name: 'Arquiteto N3', description: 'Concluir todas as aulas N3', unlocked: _moduleDone('it_ops', 'n3')),
              _Achievement(name: 'Operador Completo', description: 'Concluir as 19 aulas de IT Ops', unlocked: state.completedFor('it_ops') == repository.byId('it_ops').lessonCount),
              _Achievement(name: 'Polímata Tech', description: 'Concluir todas as 5 Masterclasses', unlocked: completed == repository.totalLessons),
            ]),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context),
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Zerar progresso local'),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  bool _moduleDone(String courseId, String moduleId) {
    final course = repository.byId(courseId);
    final module = course.modules.firstWhere((m) => m['id'].toString() == moduleId);
    final lessons = (module['lessons'] as List<dynamic>);
    return lessons.every((lesson) => state.statusFor(courseId, (lesson as Map)['id'].toString()) == 'completed');
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zerar progresso?'),
        content: const Text('Isso remove XP, aulas concluídas e pontuações salvas neste dispositivo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Zerar')),
        ],
      ),
    );
    if (ok == true) state.resetAllProgress();
  }
}

class _Achievement extends StatelessWidget {
  const _Achievement({required this.name, required this.description, required this.unlocked});
  final String name;
  final String description;
  final bool unlocked;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: unlocked ? Colors.green.withOpacity(.14) : Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(Icons.workspace_premium_rounded, color: unlocked ? Colors.green : Colors.grey),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(description),
        trailing: Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded, color: unlocked ? Colors.green : Colors.grey),
      );
}
