import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/course.dart';
import '../widgets/common.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.course, required this.state});
  final CourseData course;
  final AppState state;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String? moduleId;
  int index = 0;
  int correct = 0;
  int? selected;
  bool submitted = false;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    moduleId = widget.course.quizzes.keys.firstOrNull;
  }

  void chooseModule(String id) {
    setState(() {
      moduleId = id;
      index = 0;
      correct = 0;
      selected = null;
      submitted = false;
      finished = false;
    });
  }

  void submit() {
    if (selected == null || moduleId == null) return;
    final questions = widget.course.quizzes[moduleId!]!;
    final q = questions[index];
    setState(() {
      submitted = true;
      if (selected == (q['answer'] as num).toInt()) correct++;
    });
  }

  void next() {
    final questions = widget.course.quizzes[moduleId!]!;
    if (index >= questions.length - 1) {
      final score = ((correct / questions.length) * 100).round();
      widget.state.saveQuizScore(widget.course.descriptor.id, moduleId!, score);
      setState(() => finished = true);
      return;
    }
    setState(() {
      index++;
      selected = null;
      submitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (moduleId == null || widget.course.quizzes.isEmpty) return const EmptyHint('Este curso não possui quiz carregado.');
    final questions = widget.course.quizzes[moduleId!]!;
    final module = widget.course.modules.firstWhere((m) => m['id'].toString() == moduleId, orElse: () => widget.course.modules.first);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Kicker('Avaliações'),
        const SizedBox(height: 6),
        Text('Quiz por módulo', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.course.quizzes.keys.map((id) {
            final selectedModule = id == moduleId;
            final label = widget.course.modules.firstWhere((m) => m['id'].toString() == id, orElse: () => <String, dynamic>{'level': id})['level']?.toString() ?? id;
            return selectedModule ? FilledButton(onPressed: () => chooseModule(id), child: Text(label)) : OutlinedButton(onPressed: () => chooseModule(id), child: Text(label));
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (finished)
          _Result(
            score: ((correct / questions.length) * 100).round(),
            correct: correct,
            total: questions.length,
            best: widget.state.quizScoreFor(widget.course.descriptor.id, moduleId!),
            onAgain: () => chooseModule(moduleId!),
          )
        else
          _QuestionCard(
            moduleTitle: module['title']?.toString() ?? moduleId!,
            number: index + 1,
            total: questions.length,
            question: questions[index],
            selected: selected,
            submitted: submitted,
            onSelect: (value) => setState(() => selected = value),
            onSubmit: submit,
            onNext: next,
          ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.moduleTitle, required this.number, required this.total, required this.question, required this.selected, required this.submitted, required this.onSelect, required this.onSubmit, required this.onNext});
  final String moduleTitle;
  final int number;
  final int total;
  final Map<String, dynamic> question;
  final int? selected;
  final bool submitted;
  final ValueChanged<int> onSelect;
  final VoidCallback onSubmit;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final options = (question['options'] as List<dynamic>);
    final correct = (question['answer'] as num).toInt();
    final explanation = question['explain']?.toString() ?? question['why']?.toString() ?? '';
    return SectionCard(
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Kicker(moduleTitle)), Pill('$number/$total')]),
        const SizedBox(height: 14),
        Text(question['q']?.toString() ?? '', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        ...List.generate(options.length, (i) {
          Color? border;
          Color? background;
          if (submitted) {
            if (i == correct) {
              border = Colors.green;
              background = Colors.green.withOpacity(.08);
            } else if (i == selected) {
              border = Colors.red;
              background = Colors.red.withOpacity(.08);
            }
          } else if (i == selected) {
            border = Theme.of(context).colorScheme.primary;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: submitted ? null : () => onSelect(i),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border ?? Theme.of(context).dividerColor, width: border == null ? 1 : 1.5),
                ),
                child: Row(children: [
                  Icon(selected == i ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(options[i].toString())),
                ]),
              ),
            ),
          );
        }),
        if (submitted) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected == correct ? Colors.green.withOpacity(.09) : Colors.orange.withOpacity(.09),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(explanation, style: const TextStyle(height: 1.55)),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: onNext, icon: const Icon(Icons.arrow_forward_rounded), label: Text(number == total ? 'Ver resultado' : 'Próxima questão')),
        ] else ...[
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: selected == null ? null : onSubmit, icon: const Icon(Icons.check_rounded), label: const Text('Responder')),
        ],
      ]),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.score, required this.correct, required this.total, required this.best, required this.onAgain});
  final int score;
  final int correct;
  final int total;
  final int? best;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) => SectionCard(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Icon(score >= 70 ? Icons.emoji_events_rounded : Icons.auto_stories_rounded, size: 58, color: score >= 70 ? Colors.amber : Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text('$score%', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900)),
          Text('$correct de $total respostas corretas'),
          const SizedBox(height: 8),
          Text('Melhor resultado salvo: ${best ?? score}%', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          OutlinedButton.icon(onPressed: onAgain, icon: const Icon(Icons.replay_rounded), label: const Text('Refazer módulo')),
        ]),
      );
}

extension _IterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
