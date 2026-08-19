import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../models/course.dart';
import '../widgets/common.dart';
import 'lab_screen.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.course, required this.lesson, required this.state});

  final CourseData course;
  final Map<String, dynamic> lesson;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final accent = courseAccent(course.descriptor.id);
    final lessonId = lesson['id'].toString();
    final objectives = (lesson['objectives'] as List<dynamic>? ?? const []);
    final sections = (lesson['sections'] as List<dynamic>? ?? const []);
    final flow = (lesson['flow'] as List<dynamic>? ?? const []);
    final alerts = (lesson['alerts'] as List<dynamic>? ?? const []);
    final commands = (lesson['commands'] as List<dynamic>? ?? const []);
    final tags = (lesson['tags'] as List<dynamic>? ?? const []);
    final lab = lesson['lab'] is Map ? Map<String, dynamic>.from(lesson['lab'] as Map) : <String, dynamic>{};

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final status = state.statusFor(course.descriptor.id, lessonId);
        return Scaffold(
          appBar: AppBar(
            title: Text('${lesson['id']} · Aula', style: const TextStyle(fontWeight: FontWeight.w900)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Center(child: Pill(_statusLabel(status), icon: _statusIcon(status))),
              ),
            ],
          ),
          floatingActionButton: status == 'completed'
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => state.completeLesson(course.descriptor.id, lessonId),
                  icon: const Icon(Icons.task_alt_rounded),
                  label: const Text('Concluir aula'),
                ),
          body: SelectionArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
              children: [
                SectionCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Kicker('${lesson['level'] ?? lesson['moduleId'] ?? ''} · ${course.descriptor.shortTitle}'),
                    const SizedBox(height: 7),
                    Text(lesson['title']?.toString() ?? '', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      Pill(lesson['difficulty']?.toString() ?? 'Aula', icon: Icons.signal_cellular_alt_rounded),
                      Pill('${lesson['minutes'] ?? '—'} min', icon: Icons.schedule_rounded),
                      ...tags.map((tag) => Pill('#$tag')),
                    ]),
                    const SizedBox(height: 18),
                    Text(lesson['intro']?.toString() ?? '', style: const TextStyle(fontSize: 16, height: 1.65)),
                  ]),
                ),
                if (objectives.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Kicker('Objetivos da aula'),
                      const SizedBox(height: 10),
                      ...objectives.map((item) => _Bullet(text: item.toString(), icon: Icons.flag_rounded, color: accent)),
                    ]),
                  ),
                ],
                const SizedBox(height: 14),
                ...sections.map((raw) {
                  final section = Map<String, dynamic>.from(raw as Map);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(section['title']?.toString() ?? '', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 10),
                        Text(section['body']?.toString() ?? '', style: const TextStyle(height: 1.7)),
                      ]),
                    ),
                  );
                }),
                if (flow.isNotEmpty) ...[
                  SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Kicker('Fluxo mental / decisão'),
                      const SizedBox(height: 14),
                      for (var i = 0; i < flow.length; i++) ...[
                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          CircleAvatar(radius: 15, backgroundColor: accent.withOpacity(.15), child: Text('${i + 1}', style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 11))),
                          const SizedBox(width: 10),
                          Expanded(child: Padding(padding: const EdgeInsets.only(top: 4), child: Text(flow[i].toString(), style: const TextStyle(height: 1.5)))),
                        ]),
                        if (i < flow.length - 1)
                          Padding(padding: const EdgeInsets.only(left: 14), child: SizedBox(height: 22, child: VerticalDivider(color: accent.withOpacity(.5), width: 1))),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 14),
                ],
                ...alerts.map((raw) {
                  final alert = Map<String, dynamic>.from(raw as Map);
                  return Padding(padding: const EdgeInsets.only(bottom: 12), child: _AlertBox(alert: alert));
                }),
                if (commands.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Kicker('Comandos e exemplos'),
                      const SizedBox(height: 12),
                      for (final raw in commands) ...[
                        Builder(builder: (context) {
                          final command = Map<String, dynamic>.from(raw as Map);
                          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            CodeBox(code: command['cmd']?.toString() ?? '', label: command['shell']?.toString() ?? 'Código'),
                            if ((command['explain']?.toString() ?? '').isNotEmpty) ...[
                              const SizedBox(height: 7),
                              Text(command['explain'].toString(), style: const TextStyle(height: 1.5)),
                            ],
                            const SizedBox(height: 14),
                          ]);
                        }),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 14),
                ],
                if (lab.isNotEmpty)
                  SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Kicker('Laboratório da aula'),
                      const SizedBox(height: 7),
                      Text(lab['title']?.toString() ?? 'Prática', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      if ((lab['scenario']?.toString() ?? '').isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(lab['scenario'].toString(), style: const TextStyle(height: 1.6)),
                      ],
                      const SizedBox(height: 12),
                      ...(lab['tasks'] as List<dynamic>? ?? const []).map((task) => _Bullet(text: task.toString(), icon: Icons.checklist_rounded, color: accent)),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => state.awardXp(25, 'lesson-lab:${course.descriptor.id}:$lessonId'),
                        icon: const Icon(Icons.science_rounded),
                        label: const Text('Registrar prática +25 XP'),
                      ),
                    ]),
                  ),
                const SizedBox(height: 18),
                SectionCard(
                  child: Row(children: [
                    Icon(Icons.science_rounded, color: accent),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Playground integrado', style: TextStyle(fontWeight: FontWeight.w900)),
                      Text(course.descriptor.labTitle, style: Theme.of(context).textTheme.bodySmall),
                    ])),
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LabScreen(course: course, state: state))),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Praticar'),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                if (status != 'completed')
                  FilledButton.icon(
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: () => state.completeLesson(course.descriptor.id, lessonId),
                    icon: const Icon(Icons.task_alt_rounded),
                    label: const Text('Marcar aula como concluída'),
                  )
                else
                  SectionCard(
                    child: Row(children: [
                      const Icon(Icons.verified_rounded, color: Colors.green),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Aula concluída. O progresso e o XP estão salvos neste dispositivo.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
                    ]),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _statusLabel(String status) => switch (status) {
        'completed' => 'Concluída',
        'in_progress' => 'Em andamento',
        _ => 'Não iniciada',
      };

  static IconData _statusIcon(String status) => switch (status) {
        'completed' => Icons.check_circle_rounded,
        'in_progress' => Icons.play_circle_rounded,
        _ => Icons.radio_button_unchecked_rounded,
      };
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, required this.icon, required this.color});
  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
        ]),
      );
}

class _AlertBox extends StatelessWidget {
  const _AlertBox({required this.alert});
  final Map<String, dynamic> alert;

  @override
  Widget build(BuildContext context) {
    final type = alert['type']?.toString() ?? 'attention';
    final color = switch (type) {
      'root' => Colors.orange,
      'success' => Colors.green,
      'user' => Colors.blue,
      'director' => Colors.purple,
      _ => Colors.amber,
    };
    final icon = switch (type) {
      'root' => Icons.account_tree_rounded,
      'success' => Icons.check_circle_rounded,
      'user' => Icons.record_voice_over_rounded,
      'director' => Icons.corporate_fare_rounded,
      _ => Icons.warning_amber_rounded,
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(.09), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(.35))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(alert['title']?.toString() ?? 'Atenção', style: TextStyle(fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(alert['text']?.toString() ?? '', style: const TextStyle(height: 1.55)),
        ])),
      ]),
    );
  }
}
