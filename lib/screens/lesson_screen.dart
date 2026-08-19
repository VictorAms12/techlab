import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/course_meta.dart';
import '../models/course.dart';
import '../widgets/common.dart';
import 'lab_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.course, required this.lesson, required this.state});
  final CourseData course;
  final Map<String, dynamic> lesson;
  final AppState state;
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int stage = 0;
  static const stages = [('Aprender', Icons.menu_book_rounded), ('Entender', Icons.psychology_rounded), ('Aplicar', Icons.code_rounded), ('Diagnosticar', Icons.troubleshoot_rounded), ('Revisar', Icons.task_alt_rounded)];

  Map<String, dynamic> get _deep {
    final raw = widget.lesson['deep'];
    if (raw is! Map) return const {};
    final deep = Map<String, dynamic>.from(raw);
    final workspace = deep['workspace'];
    return workspace is Map ? Map<String, dynamic>.from(workspace) : const {};
  }

  Map<String, dynamic> _phase(String key) {
    final raw = _deep[key];
    return raw is Map ? Map<String, dynamic>.from(raw) : const {};
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final lesson = widget.lesson;
    final state = widget.state;
    final accent = courseAccent(course.descriptor.id);
    final lessonId = lesson['id'].toString();
    final objectives = lesson['objectives'] as List<dynamic>? ?? const [];
    final tags = lesson['tags'] as List<dynamic>? ?? const [];

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final status = state.statusFor(course.descriptor.id, lessonId);
        return Scaffold(
          appBar: AppBar(
            title: Text('${lesson['id']} · Learning Workspace', style: const TextStyle(fontWeight: FontWeight.w900)),
            actions: [Padding(padding: const EdgeInsets.only(right: 10), child: Center(child: Pill(_statusLabel(status), icon: _statusIcon(status))))],
          ),
          body: SelectionArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
              children: [
                _LessonHero(course: course, lesson: lesson, accent: accent, tags: tags, objectives: objectives),
                const SizedBox(height: 14),
                _StageNavigator(selected: stage, accent: accent, onChanged: (value) => setState(() => stage = value)),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey(stage),
                    child: switch (stage) {
                      0 => _LearnStage(lesson: lesson, data: _phase('learn'), accent: accent),
                      1 => _UnderstandStage(lesson: lesson, data: _phase('understand'), accent: accent),
                      2 => _ApplyStage(course: course, lesson: lesson, data: _phase('apply'), state: state, accent: accent),
                      3 => _DiagnoseStage(lesson: lesson, data: _phase('diagnose'), accent: accent),
                      _ => _ReviewStage(course: course, lesson: lesson, data: _phase('review'), state: state, accent: accent, status: status),
                    },
                  ),
                ),
                const SizedBox(height: 18),
                _StageFooter(stage: stage, onPrevious: stage == 0 ? null : () => setState(() => stage--), onNext: stage == stages.length - 1 ? null : () => setState(() => stage++)),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _statusLabel(String status) => switch (status) {'completed' => 'Concluída', 'in_progress' => 'Em andamento', _ => 'Não iniciada'};
  static IconData _statusIcon(String status) => switch (status) {'completed' => Icons.check_circle_rounded, 'in_progress' => Icons.play_circle_rounded, _ => Icons.radio_button_unchecked_rounded};
}

class _LessonHero extends StatelessWidget {
  const _LessonHero({required this.course, required this.lesson, required this.accent, required this.tags, required this.objectives});
  final CourseData course;
  final Map<String, dynamic> lesson;
  final Color accent;
  final List<dynamic> tags;
  final List<dynamic> objectives;
  @override
  Widget build(BuildContext context) => SectionCard(
    padding: const EdgeInsets.all(24),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Kicker('${lesson['level'] ?? lesson['moduleId'] ?? ''} · ${course.descriptor.shortTitle}'),
      const SizedBox(height: 7),
      Text(lesson['title']?.toString() ?? '', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.1)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [Pill(lesson['difficulty']?.toString() ?? 'Aula', icon: Icons.signal_cellular_alt_rounded), Pill('${lesson['minutes'] ?? '—'} min', icon: Icons.schedule_rounded), const Pill('Workspace v2', icon: Icons.auto_awesome_rounded), ...tags.map((tag) => Pill('#$tag'))]),
      if (objectives.isNotEmpty) ...[
        const SizedBox(height: 20),
        Text('Ao final, você deve conseguir:', style: TextStyle(fontWeight: FontWeight.w900, color: accent)),
        const SizedBox(height: 9),
        ...objectives.map((item) => _Bullet(text: item.toString(), icon: Icons.flag_rounded, color: accent)),
      ],
    ]),
  );
}

class _StageNavigator extends StatelessWidget {
  const _StageNavigator({required this.selected, required this.accent, required this.onChanged});
  final int selected;
  final Color accent;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Expanded(child: Text('Etapas da aula', style: TextStyle(fontWeight: FontWeight.w900))), Text('${selected + 1}/5', style: TextStyle(color: accent, fontWeight: FontWeight.w900))]),
    const SizedBox(height: 8),
    LinearProgressIndicator(value: (selected + 1) / 5, minHeight: 5, borderRadius: BorderRadius.circular(99)),
    const SizedBox(height: 10),
    SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: List.generate(_LessonScreenState.stages.length, (index) {
      final data = _LessonScreenState.stages[index];
      final active = index == selected;
      return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(selected: active, onSelected: (_) => onChanged(index), avatar: Icon(data.$2, size: 17, color: active ? accent : null), label: Text(data.$1, style: TextStyle(fontWeight: active ? FontWeight.w900 : FontWeight.w700))));
    }))),
  ]);
}

class _LearnStage extends StatelessWidget {
  const _LearnStage({required this.lesson, required this.data, required this.accent});
  final Map<String, dynamic> lesson;
  final Map<String, dynamic> data;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final overview = data['overview']?.toString() ?? lesson['intro']?.toString() ?? '';
    final prerequisites = data['prerequisites'] as List<dynamic>? ?? const [];
    final theory = data['theory'] as List<dynamic>? ?? (lesson['sections'] as List<dynamic>? ?? const []);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _StageHeading(kicker: 'APRENDER', title: 'Construa a base antes de decorar detalhes', text: 'Comece pelo problema que o conceito resolve e só depois avance para nomenclatura, regras e ferramentas.'),
      _LongText(text: overview),
      if (prerequisites.isNotEmpty) ...[const SizedBox(height: 18), SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Kicker('Antes de avançar'), const SizedBox(height: 10), ...prerequisites.map((item) => _Bullet(text: item.toString(), icon: Icons.check_circle_outline_rounded, color: accent))]))],
      const SizedBox(height: 26),
      for (final raw in theory) ...[Builder(builder: (_) { final block = Map<String, dynamic>.from(raw as Map); return _ReadingBlock(title: block['title']?.toString() ?? '', body: block['body']?.toString() ?? '', accent: accent); }), const SizedBox(height: 24)],
    ]);
  }
}

class _UnderstandStage extends StatelessWidget {
  const _UnderstandStage({required this.lesson, required this.data, required this.accent});
  final Map<String, dynamic> lesson;
  final Map<String, dynamic> data;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final mentalModel = data['mentalModel']?.toString() ?? '';
    final internals = data['internals'] as List<dynamic>? ?? const [];
    final flow = lesson['flow'] as List<dynamic>? ?? const [];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _StageHeading(kicker: 'ENTENDER', title: 'Veja o mecanismo por baixo da definição', text: 'Aqui o objetivo é acompanhar estados, dependências, decisões e efeitos observáveis.'),
      if (mentalModel.isNotEmpty) SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Kicker('Modelo mental'), const SizedBox(height: 9), Text(mentalModel, style: const TextStyle(fontSize: 16, height: 1.7))])),
      if (flow.isNotEmpty) ...[const SizedBox(height: 20), const Kicker('Fluxo original da aula'), const SizedBox(height: 12), for (var i = 0; i < flow.length; i++) _FlowStep(number: i + 1, text: flow[i].toString(), accent: accent, last: i == flow.length - 1)],
      if (internals.isNotEmpty) ...[const SizedBox(height: 24), const Kicker('O que acontece em cada etapa'), const SizedBox(height: 12), for (final raw in internals) ...[Builder(builder: (_) { final block = Map<String, dynamic>.from(raw as Map); return _ReadingBlock(title: block['title']?.toString() ?? '', body: block['body']?.toString() ?? '', accent: accent); }), const SizedBox(height: 18)]],
    ]);
  }
}

class _ApplyStage extends StatelessWidget {
  const _ApplyStage({required this.course, required this.lesson, required this.data, required this.state, required this.accent});
  final CourseData course; final Map<String, dynamic> lesson; final Map<String, dynamic> data; final AppState state; final Color accent;
  @override
  Widget build(BuildContext context) {
    final examples = data['workedExamples'] as List<dynamic>? ?? const [];
    final rawCase = data['caseStudy'];
    final caseStudy = rawCase is Map ? Map<String, dynamic>.from(rawCase) : <String, dynamic>{};
    final lab = lesson['lab'] is Map ? Map<String, dynamic>.from(lesson['lab'] as Map) : <String, dynamic>{};
    final tasks = lab['tasks'] as List<dynamic>? ?? const [];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _StageHeading(kicker: 'APLICAR', title: 'Transforme conceito em procedimento', text: 'Leia exemplos com intenção: identifique entrada, decisão, saída e como você validaria o resultado.'),
      for (final raw in examples) ...[Builder(builder: (_) { final ex = Map<String, dynamic>.from(raw as Map); return SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [CodeBox(code: ex['code']?.toString() ?? '', label: ex['label']?.toString() ?? 'Exemplo'), const SizedBox(height: 10), Text(ex['explanation']?.toString() ?? '', style: const TextStyle(height: 1.65))])); }), const SizedBox(height: 14)],
      if (caseStudy.isNotEmpty) ...[const SizedBox(height: 6), SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Caso aplicado'), const SizedBox(height: 7), Text(caseStudy['title']?.toString() ?? 'Caso prático', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)), const SizedBox(height: 12),
        _CasePart(label: 'Contexto', text: caseStudy['context']?.toString() ?? ''), _CasePart(label: 'Como analisar', text: caseStudy['analysis']?.toString() ?? ''), _CasePart(label: 'Critério de resolução', text: caseStudy['resolution']?.toString() ?? ''),
        if (tasks.isNotEmpty) ...[const SizedBox(height: 6), const Text('Tarefas originais do laboratório', style: TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 8), ...tasks.map((task) => _Bullet(text: task.toString(), icon: Icons.checklist_rounded, color: accent))],
        const SizedBox(height: 10), Wrap(spacing: 9, runSpacing: 9, children: [OutlinedButton.icon(onPressed: () => state.awardXp(25, 'lesson-lab:${course.descriptor.id}:${lesson['id']}'), icon: const Icon(Icons.science_rounded), label: const Text('Registrar prática +25 XP')), FilledButton.tonalIcon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LabScreen(course: course, state: state))), icon: const Icon(Icons.play_arrow_rounded), label: Text(course.descriptor.labTitle))]),
      ]))],
    ]);
  }
}

class _DiagnoseStage extends StatelessWidget {
  const _DiagnoseStage({required this.lesson, required this.data, required this.accent});
  final Map<String, dynamic> lesson; final Map<String, dynamic> data; final Color accent;
  @override
  Widget build(BuildContext context) {
    final alerts = lesson['alerts'] as List<dynamic>? ?? const [];
    final mistakes = data['commonMistakes'] as List<dynamic>? ?? const [];
    final troubleshooting = data['troubleshooting'] as List<dynamic>? ?? const [];
    final bestPractices = data['bestPractices'] as List<dynamic>? ?? const [];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _StageHeading(kicker: 'DIAGNOSTICAR', title: 'Aprenda a reconhecer falhas de raciocínio', text: 'A técnica fica útil quando você sabe diferenciar sintoma, hipótese, evidência e ação segura.'),
      for (final raw in alerts) ...[_AlertBox(alert: Map<String, dynamic>.from(raw as Map)), const SizedBox(height: 12)],
      if (mistakes.isNotEmpty) ...[const SizedBox(height: 10), const Kicker('Erros comuns e armadilhas'), const SizedBox(height: 12), for (final raw in mistakes) ...[Builder(builder: (_) { final item = Map<String, dynamic>.from(raw as Map); return _ReadingBlock(title: item['title']?.toString() ?? 'Armadilha', body: item['body']?.toString() ?? '', accent: Colors.orange); }), const SizedBox(height: 16)]],
      if (troubleshooting.isNotEmpty) ...[const SizedBox(height: 12), const Kicker('Troubleshooting guiado'), const SizedBox(height: 12), for (final raw in troubleshooting) ...[_TroubleshootingRow(item: Map<String, dynamic>.from(raw as Map), accent: accent), const SizedBox(height: 10)]],
      if (bestPractices.isNotEmpty) ...[const SizedBox(height: 16), SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Kicker('Boas práticas'), const SizedBox(height: 10), ...bestPractices.map((item) => _Bullet(text: item.toString(), icon: Icons.verified_rounded, color: Colors.green))]))],
    ]);
  }
}

class _ReviewStage extends StatelessWidget {
  const _ReviewStage({required this.course, required this.lesson, required this.data, required this.state, required this.accent, required this.status});
  final CourseData course; final Map<String, dynamic> lesson; final Map<String, dynamic> data; final AppState state; final Color accent; final String status;
  @override
  Widget build(BuildContext context) {
    final summary = data['summary']?.toString() ?? lesson['intro']?.toString() ?? '';
    final checkpoints = data['checkpoints'] as List<dynamic>? ?? const [];
    final rawChallenge = data['challenge'];
    final challenge = rawChallenge is Map ? Map<String, dynamic>.from(rawChallenge) : <String, dynamic>{};
    final hints = challenge['hints'] as List<dynamic>? ?? const [];
    final solution = challenge['solution'] as List<dynamic>? ?? const [];
    final next = data['nextConnection']?.toString() ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _StageHeading(kicker: 'REVISAR', title: 'Consolide e prove que entendeu', text: 'A revisão termina com um desafio. Tente resolver antes de abrir as pistas ou a solução comentada.'),
      _LongText(text: summary),
      if (checkpoints.isNotEmpty) ...[const SizedBox(height: 20), SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Kicker('Checklist de domínio'), const SizedBox(height: 10), ...checkpoints.map((item) => _Bullet(text: item.toString(), icon: Icons.check_box_outlined, color: accent))]))],
      if (challenge.isNotEmpty) ...[const SizedBox(height: 16), SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Desafio da aula'), const SizedBox(height: 9), Text(challenge['prompt']?.toString() ?? '', style: const TextStyle(fontSize: 16, height: 1.65, fontWeight: FontWeight.w600)),
        if (hints.isNotEmpty) ...[const SizedBox(height: 12), ExpansionTile(tilePadding: EdgeInsets.zero, title: const Text('Abrir pistas', style: TextStyle(fontWeight: FontWeight.w900)), children: hints.map((item) => _Bullet(text: item.toString(), icon: Icons.lightbulb_outline_rounded, color: Colors.amber.shade700)).toList())],
        if (solution.isNotEmpty) ExpansionTile(tilePadding: EdgeInsets.zero, title: const Text('Ver solução comentada', style: TextStyle(fontWeight: FontWeight.w900)), children: [for (var i = 0; i < solution.length; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: _CasePart(label: solution.length > 1 ? 'Resposta ${i + 1}' : 'Resposta-modelo', text: solution[i].toString()))]),
      ]))],
      if (next.isNotEmpty) ...[const SizedBox(height: 16), SectionCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.route_rounded, color: accent), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Conexão com a próxima etapa', style: TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text(next, style: const TextStyle(height: 1.55))]))]))],
      const SizedBox(height: 18),
      if (status != 'completed') FilledButton.icon(style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)), onPressed: () => state.completeLesson(course.descriptor.id, lesson['id'].toString()), icon: const Icon(Icons.task_alt_rounded), label: const Text('Marcar aula como concluída')) else SectionCard(child: Row(children: [const Icon(Icons.verified_rounded, color: Colors.green), const SizedBox(width: 10), Expanded(child: Text('Aula concluída. O progresso e o XP estão salvos neste dispositivo.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)))])),
    ]);
  }
}

class _StageHeading extends StatelessWidget {
  const _StageHeading({required this.kicker, required this.title, required this.text}); final String kicker; final String title; final String text;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kicker(kicker), const SizedBox(height: 6), Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)), const SizedBox(height: 8), Text(text, style: TextStyle(height: 1.55, color: Theme.of(context).colorScheme.onSurfaceVariant))]));
}

class _ReadingBlock extends StatelessWidget {
  const _ReadingBlock({required this.title, required this.body, required this.accent}); final String title; final String body; final Color accent;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.only(left: 18), decoration: BoxDecoration(border: Border(left: BorderSide(color: accent.withValues(alpha: .7), width: 3))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)), const SizedBox(height: 10), _LongText(text: body)]));
}

class _LongText extends StatelessWidget {
  const _LongText({required this.text}); final String text;
  @override Widget build(BuildContext context) { final paragraphs = text.split(RegExp(r'\n\s*\n')).where((e) => e.trim().isNotEmpty).toList(); return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (var i = 0; i < paragraphs.length; i++) ...[Text(paragraphs[i].trim(), style: const TextStyle(fontSize: 16, height: 1.75)), if (i < paragraphs.length - 1) const SizedBox(height: 12)]]); }
}

class _FlowStep extends StatelessWidget {
  const _FlowStep({required this.number, required this.text, required this.accent, required this.last}); final int number; final String text; final Color accent; final bool last;
  @override Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Column(children: [CircleAvatar(radius: 16, backgroundColor: accent.withValues(alpha: .14), child: Text('$number', style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 11))), if (!last) Container(width: 2, height: 34, color: accent.withValues(alpha: .28))]), const SizedBox(width: 11), Expanded(child: Padding(padding: const EdgeInsets.only(top: 5), child: Text(text, style: const TextStyle(height: 1.5, fontWeight: FontWeight.w700))))]);
}

class _CasePart extends StatelessWidget {
  const _CasePart({required this.label, required this.text}); final String label; final String text;
  @override Widget build(BuildContext context) { if (text.isEmpty) return const SizedBox.shrink(); return Padding(padding: const EdgeInsets.only(bottom: 13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.primary)), const SizedBox(height: 4), Text(text, style: const TextStyle(height: 1.6))])); }
}

class _TroubleshootingRow extends StatelessWidget {
  const _TroubleshootingRow({required this.item, required this.accent}); final Map<String, dynamic> item; final Color accent;
  @override Widget build(BuildContext context) => SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.report_problem_outlined, color: accent, size: 20), const SizedBox(width: 9), Expanded(child: Text(item['symptom']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w900, height: 1.45)))]), const Divider(height: 24), _CasePart(label: 'Hipótese', text: item['hypothesis']?.toString() ?? ''), _CasePart(label: 'Ação de validação', text: item['action']?.toString() ?? '')]));
}

class _StageFooter extends StatelessWidget {
  const _StageFooter({required this.stage, required this.onPrevious, required this.onNext}); final int stage; final VoidCallback? onPrevious; final VoidCallback? onNext;
  @override Widget build(BuildContext context) => Row(children: [if (onPrevious != null) OutlinedButton.icon(onPressed: onPrevious, icon: const Icon(Icons.arrow_back_rounded), label: const Text('Anterior')), const Spacer(), if (onNext != null) FilledButton.icon(onPressed: onNext, icon: const Icon(Icons.arrow_forward_rounded), label: Text('Ir para ${_LessonScreenState.stages[stage + 1].$1}'))]);
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, required this.icon, required this.color}); final String text; final IconData icon; final Color color;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 16, color: color), const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(height: 1.5)))]));
}

class _AlertBox extends StatelessWidget {
  const _AlertBox({required this.alert}); final Map<String, dynamic> alert;
  @override Widget build(BuildContext context) {
    final type = alert['type']?.toString() ?? 'attention';
    final color = switch (type) {'root' => Colors.orange, 'success' => Colors.green, 'user' || 'script' => Colors.blue, 'director' => Colors.purple, _ => Colors.amber};
    final icon = switch (type) {'root' => Icons.account_tree_rounded, 'success' => Icons.check_circle_rounded, 'user' || 'script' => Icons.record_voice_over_rounded, 'director' => Icons.corporate_fare_rounded, _ => Icons.warning_amber_rounded};
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: color.withValues(alpha: .09), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: .35))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(alert['title']?.toString() ?? 'Atenção', style: TextStyle(fontWeight: FontWeight.w900, color: color)), const SizedBox(height: 4), Text(alert['text']?.toString() ?? '', style: const TextStyle(height: 1.55))]))]));
  }
}
