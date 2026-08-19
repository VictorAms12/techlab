import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/course.dart';
import '../widgets/common.dart';

class ItOpsLab extends StatefulWidget {
  const ItOpsLab({super.key, required this.course, required this.state});
  final CourseData course;
  final AppState state;

  @override
  State<ItOpsLab> createState() => _ItOpsLabState();
}

class _ItOpsLabState extends State<ItOpsLab> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, icon: Icon(Icons.terminal_rounded), label: Text('Terminal CLI')),
            ButtonSegment(value: 1, icon: Icon(Icons.confirmation_number_rounded), label: Text('ITSM Tickets')),
          ],
          selected: {tab},
          onSelectionChanged: (values) => setState(() => tab = values.first),
        ),
        const SizedBox(height: 14),
        if (tab == 0) _Terminal(course: widget.course) else _Tickets(course: widget.course, state: widget.state),
      ]);
}

class _Terminal extends StatefulWidget {
  const _Terminal({required this.course});
  final CourseData course;

  @override
  State<_Terminal> createState() => _TerminalState();
}

class _TerminalState extends State<_Terminal> {
  String shell = 'PowerShell';
  final input = TextEditingController();
  final List<_TerminalEntry> history = [];

  @override
  void initState() {
    super.initState();
    history.add(_TerminalEntry('help', widget.course.terminalCommands['help'] ?? 'Digite um comando.'));
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  String get prompt => switch (shell) {
        'CMD' => r'C:\Ops>',
        'Bash' => r'student@lab01:~$',
        _ => r'PS C:\Ops>',
      };

  void run() {
    final raw = input.text.trim();
    if (raw.isEmpty) return;
    if (raw.toLowerCase() == 'clear' || raw.toLowerCase() == 'cls') {
      setState(() {
        history.clear();
        input.clear();
      });
      return;
    }
    final found = widget.course.terminalCommands.entries.where((e) => e.key.toLowerCase() == raw.toLowerCase()).firstOrNull;
    final output = found?.value ?? _fallback(raw);
    setState(() {
      history.add(_TerminalEntry(raw, output));
      input.clear();
    });
  }

  String _fallback(String raw) {
    final cmd = raw.toLowerCase();
    if (cmd.startsWith('ping ')) {
      return 'Pinging ${raw.substring(5)} with 32 bytes of data:\nReply: bytes=32 time=12ms TTL=120\nReply: bytes=32 time=13ms TTL=120\n\nPackets: Sent = 2, Received = 2, Lost = 0 (0% loss)';
    }
    if (cmd.startsWith('nslookup ')) {
      return 'Server: dc01.empresa.local\nAddress: 10.20.0.10\n\nName: ${raw.substring(9)}\nAddress: 10.20.30.15';
    }
    if (cmd.startsWith('systemctl status ')) {
      return '● ${raw.substring(17)}.service\n   Loaded: loaded\n   Active: active (running)\n   Main PID: 2184\n   Memory: 22.4M';
    }
    return 'Comando não mapeado neste laboratório: $raw\nDigite "help" para ver exemplos aceitos. O terminal é simulado e não executa comandos reais.';
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF1E293B))),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              const Icon(Icons.terminal_rounded, color: Color(0xFF34D399), size: 19),
              const SizedBox(width: 8),
              const Text('CLI Sandbox', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFE2E8F0))),
              const Spacer(),
              DropdownButton<String>(
                value: shell,
                dropdownColor: const Color(0xFF0F172A),
                items: ['PowerShell', 'CMD', 'Bash'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
                onChanged: (value) => setState(() => shell = value ?? shell),
              ),
              IconButton(onPressed: () => setState(history.clear), icon: const Icon(Icons.restart_alt_rounded, color: Color(0xFF94A3B8))),
            ]),
          ),
          const Divider(height: 1, color: Color(0xFF1E293B)),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 360, maxHeight: 580),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(14),
              children: [
                const Text('IT Ops Masterclass CLI Emulator · ambiente educacional simulado', style: TextStyle(color: Color(0xFF64748B), fontFamily: 'monospace')),
                const SizedBox(height: 12),
                ...history.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SelectableText('$prompt ${entry.command}', style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0))),
                        const SizedBox(height: 3),
                        SelectableText(entry.output, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFF94A3B8), height: 1.45)),
                      ]),
                    )),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(padding: const EdgeInsets.only(top: 13), child: Text(prompt, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0)))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: input,
                      style: const TextStyle(fontFamily: 'monospace', color: Colors.white),
                      onSubmitted: (_) => run(),
                      decoration: const InputDecoration(hintText: 'digite help...', border: InputBorder.none),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ]),
      );
}

class _TerminalEntry {
  const _TerminalEntry(this.command, this.output);
  final String command;
  final String output;
}

class _Tickets extends StatefulWidget {
  const _Tickets({required this.course, required this.state});
  final CourseData course;
  final AppState state;

  @override
  State<_Tickets> createState() => _TicketsState();
}

class _TicketsState extends State<_Tickets> {
  String level = 'N1';
  final Map<String, int> indexes = {'N1': 0, 'N2': 0, 'N3': 0};
  final List<Map<String, dynamic>> outputs = [];
  int? selected;
  bool submitted = false;

  Map<String, dynamic> get ticket {
    final pool = widget.course.tickets.where((t) => t['level'] == level).toList();
    return pool[indexes[level]! % pool.length];
  }

  void resetDecision() {
    outputs.clear();
    selected = null;
    submitted = false;
  }

  void next() {
    setState(() {
      indexes[level] = indexes[level]! + 1;
      resetDecision();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final tests = (t['tests'] as List<dynamic>);
    final choices = (t['choices'] as List<dynamic>);
    final correct = (t['correct'] as num).toInt();
    return Column(children: [
      Row(children: [
        Expanded(
          child: SegmentedButton<String>(
            segments: ['N1', 'N2', 'N3'].map((l) => ButtonSegment(value: l, label: Text(l))).toList(),
            selected: {level},
            onSelectionChanged: (values) => setState(() {
              level = values.first;
              resetDecision();
            }),
          ),
        ),
        const SizedBox(width: 10),
        Pill('${t['id']} · ${t['priority']}'),
      ]),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 850;
        final left = _TicketDescription(ticket: t, tests: tests, outputs: outputs, onTest: (test) {
          if (!outputs.any((o) => o['label'] == test['label'])) setState(() => outputs.add(Map<String, dynamic>.from(test as Map)));
        });
        final right = _TicketDecision(ticket: t, choices: choices, correct: correct, selected: selected, submitted: submitted, onSelect: (i) => setState(() => selected = i), onSubmit: () {
          if (selected == null) return;
          setState(() => submitted = true);
          if (selected == correct) widget.state.awardXp(60, 'ticket:${t['id']}');
        }, onNext: next);
        if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 14), Expanded(child: right)]);
        return Column(children: [left, const SizedBox(height: 14), right]);
      }),
    ]);
  }
}

class _TicketDescription extends StatelessWidget {
  const _TicketDescription({required this.ticket, required this.tests, required this.outputs, required this.onTest});
  final Map<String, dynamic> ticket;
  final List<dynamic> tests;
  final List<Map<String, dynamic>> outputs;
  final ValueChanged<dynamic> onTest;

  @override
  Widget build(BuildContext context) => Column(children: [
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Kicker('Ticket ativo'),
            const SizedBox(height: 5),
            Text(ticket['title'].toString(), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(ticket['user'].toString(), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            Text(ticket['description'].toString(), style: const TextStyle(height: 1.55)),
            const SizedBox(height: 14),
            const Kicker('Diálogo'),
            const SizedBox(height: 8),
            ...(ticket['dialogue'] as List<dynamic>).map((raw) {
              final pair = raw as List<dynamic>;
              final analyst = pair[0] == 'Analista';
              return Align(
                alignment: analyst ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  constraints: const BoxConstraints(maxWidth: 480),
                  decoration: BoxDecoration(color: analyst ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(13)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(pair[0].toString(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)), const SizedBox(height: 2), Text(pair[1].toString())]),
                ),
              );
            }),
            const SizedBox(height: 10),
            const Kicker('Testes disponíveis'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: tests.map((test) => OutlinedButton(onPressed: () => onTest(test), child: Text((test as Map)['label'].toString(), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)))).toList()),
          ]),
        ),
        const SizedBox(height: 12),
        CodeBox(
          label: 'Resultados do diagnóstico',
          copyable: false,
          code: outputs.isEmpty ? 'Execute um teste para coletar evidências...' : outputs.map((o) => '\$ ${o['label']}\n${o['output']}').join('\n\n'),
        ),
      ]);
}

class _TicketDecision extends StatelessWidget {
  const _TicketDecision({required this.ticket, required this.choices, required this.correct, required this.selected, required this.submitted, required this.onSelect, required this.onSubmit, required this.onNext});
  final Map<String, dynamic> ticket;
  final List<dynamic> choices;
  final int correct;
  final int? selected;
  final bool submitted;
  final ValueChanged<int> onSelect;
  final VoidCallback onSubmit;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('Decisão final'),
          const SizedBox(height: 10),
          ...List.generate(choices.length, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: BorderSide(color: selected == i ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor)),
                  leading: Icon(selected == i ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                  title: Text(choices[i].toString()),
                  onTap: submitted ? null : () => onSelect(i),
                ),
              )),
          if (!submitted)
            FilledButton.icon(onPressed: selected == null ? null : onSubmit, icon: const Icon(Icons.send_rounded), label: const Text('Registrar solução'))
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: selected == correct ? Colors.green.withOpacity(.10) : Colors.red.withOpacity(.10), borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(selected == correct ? '+60 XP · Decisão correta' : 'Decisão incorreta', style: TextStyle(fontWeight: FontWeight.w900, color: selected == correct ? Colors.green : Colors.red)),
                const SizedBox(height: 5),
                Text(ticket['explanation'].toString(), style: const TextStyle(height: 1.5)),
              ]),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: onNext, icon: const Icon(Icons.navigate_next_rounded), label: const Text('Próximo chamado')),
          ],
        ]),
      );
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
