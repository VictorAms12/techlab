import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/common.dart';

class ArchitectureLab extends StatefulWidget {
  const ArchitectureLab({super.key, required this.state});
  final AppState state;

  @override
  State<ArchitectureLab> createState() => _ArchitectureLabState();
}

class _ArchitectureLabState extends State<ArchitectureLab> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(children: [
        _LabTabs(
          labels: const ['Conversor', 'CPU Stepper', 'Cache', 'Performance'],
          icons: const [Icons.numbers_rounded, Icons.memory_rounded, Icons.view_module_rounded, Icons.speed_rounded],
          selected: tab,
          onChanged: (i) => setState(() => tab = i),
        ),
        const SizedBox(height: 14),
        switch (tab) {
          0 => const _BinaryLab(),
          1 => _CpuLab(state: widget.state),
          2 => _CacheLab(state: widget.state),
          _ => const _PerformanceLab(),
        },
      ]);
}

class _BinaryLab extends StatefulWidget {
  const _BinaryLab();

  @override
  State<_BinaryLab> createState() => _BinaryLabState();
}

class _BinaryLabState extends State<_BinaryLab> {
  int base = 10;
  final controller = TextEditingController(text: '47');

  int get value {
    final raw = controller.text.replaceAll(RegExp(r'\s'), '');
    final parsed = int.tryParse(raw, radix: base) ?? 0;
    return parsed.clamp(0, 0xffffffff).toInt();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = value;
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Representação numérica'),
        const SizedBox(height: 4),
        Text('Conversor binário · decimal · hexadecimal', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        Row(children: [
          SizedBox(
            width: 150,
            child: DropdownButtonFormField<int>(
              value: base,
              items: const [DropdownMenuItem(value: 10, child: Text('Decimal')), DropdownMenuItem(value: 2, child: Text('Binário')), DropdownMenuItem(value: 16, child: Text('Hexadecimal'))],
              onChanged: (v) => setState(() => base = v ?? 10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: controller, onChanged: (_) => setState(() {}), style: const TextStyle(fontFamily: 'monospace'))),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 10, children: [
          _ValueBox(label: 'Decimal', value: n.toRadixString(10)),
          _ValueBox(label: 'Binário', value: n.toRadixString(2).padLeft(8, '0')),
          _ValueBox(label: 'Hex', value: '0x${n.toRadixString(16).toUpperCase()}'),
        ]),
      ]),
    );
  }
}

class _ValueBox extends StatelessWidget {
  const _ValueBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          SelectableText(value, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0))),
        ]),
      );
}

class _CpuLab extends StatefulWidget {
  const _CpuLab({required this.state});
  final AppState state;

  @override
  State<_CpuLab> createState() => _CpuLabState();
}

class _CpuLabState extends State<_CpuLab> {
  int step = 0;
  static const stages = ['FETCH', 'DECODE', 'READ OPERANDS', 'EXECUTE', 'WRITE-BACK'];
  static const descriptions = [
    'PC=0x00401000. A instrução ADD R1,R2,R3 é buscada na cache de instruções.',
    'O opcode ADD e os campos R1, R2 e R3 são interpretados pela unidade de decode.',
    'Os valores de R2=12 e R3=30 são lidos do arquivo de registradores.',
    'A ALU executa 12 + 30 = 42 e produz flags/status internos.',
    'O resultado 42 é gravado em R1 e a instrução pode ser aposentada.',
  ];

  void next() {
    final n = math.min(step + 1, stages.length - 1);
    setState(() => step = n);
    if (n == stages.length - 1) widget.state.awardXp(40, 'arch-cpu-stepper');
  }

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kicker('Fetch–Decode–Execute'), SizedBox(height: 4), Text('CPU Stepper', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))])),
            IconButton(onPressed: () => setState(() => step = 0), icon: const Icon(Icons.restart_alt_rounded)),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 7, runSpacing: 7, children: List.generate(stages.length, (i) => Pill('${i + 1}. ${stages[i]}', icon: i < step ? Icons.check_rounded : i == step ? Icons.play_arrow_rounded : Icons.circle_outlined))),
          const SizedBox(height: 14),
          CodeBox(code: descriptions[step], label: stages[step], copyable: false),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: step == stages.length - 1 ? null : next, icon: const Icon(Icons.skip_next_rounded), label: const Text('Próximo ciclo')),
        ]),
      );
}

class _CacheLab extends StatefulWidget {
  const _CacheLab({required this.state});
  final AppState state;

  @override
  State<_CacheLab> createState() => _CacheLabState();
}

class _CacheLabState extends State<_CacheLab> {
  final seq = TextEditingController(text: '0,4,0,4,1,5');
  int lines = 4;

  @override
  void dispose() {
    seq.dispose();
    super.dispose();
  }

  _CacheResult calculate() {
    final cache = List<int?>.filled(lines, null);
    final rows = <_CacheRow>[];
    var hits = 0;
    var misses = 0;
    for (final raw in seq.text.split(',')) {
      final block = int.tryParse(raw.trim());
      if (block == null) continue;
      final index = ((block % lines) + lines) % lines;
      final before = cache[index];
      final hit = before == block;
      if (hit) hits++; else misses++;
      rows.add(_CacheRow(block, index, before, hit));
      cache[index] = block;
    }
    return _CacheResult(rows, hits, misses, rows.isEmpty ? 0 : (hits / rows.length * 100).round());
  }

  @override
  Widget build(BuildContext context) {
    final result = calculate();
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Cache direct-mapped'),
        const SizedBox(height: 4),
        Text('Simulador de hits, misses e conflitos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: TextField(controller: seq, onChanged: (_) => setState(() {}), style: const TextStyle(fontFamily: 'monospace'))),
          const SizedBox(width: 10),
          SizedBox(width: 120, child: DropdownButtonFormField<int>(value: lines, items: [2, 4, 8, 16].map((n) => DropdownMenuItem(value: n, child: Text('$n linhas'))).toList(), onChanged: (v) => setState(() => lines = v ?? 4))),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [Pill('Hits: ${result.hits}'), Pill('Misses: ${result.misses}'), Pill('Hit rate: ${result.rate}%')]),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [DataColumn(label: Text('Bloco')), DataColumn(label: Text('Linha')), DataColumn(label: Text('Anterior')), DataColumn(label: Text('Resultado'))],
            rows: result.rows.map((row) => DataRow(cells: [DataCell(Text('${row.block}')), DataCell(Text('${row.index}')), DataCell(Text(row.before?.toString() ?? 'vazia')), DataCell(Text(row.hit ? 'HIT' : 'MISS', style: TextStyle(fontWeight: FontWeight.w900, color: row.hit ? Colors.green : Colors.orange)))])).toList(),
          ),
        ),
        OutlinedButton(onPressed: () => widget.state.awardXp(40, 'arch-cache-lab'), child: const Text('Registrar prática +40 XP')),
      ]),
    );
  }
}

class _CacheRow {
  const _CacheRow(this.block, this.index, this.before, this.hit);
  final int block;
  final int index;
  final int? before;
  final bool hit;
}

class _CacheResult {
  const _CacheResult(this.rows, this.hits, this.misses, this.rate);
  final List<_CacheRow> rows;
  final int hits;
  final int misses;
  final int rate;
}

class _PerformanceLab extends StatefulWidget {
  const _PerformanceLab();

  @override
  State<_PerformanceLab> createState() => _PerformanceLabState();
}

class _PerformanceLabState extends State<_PerformanceLab> {
  final hit = TextEditingController(text: '1');
  final miss = TextEditingController(text: '5');
  final penalty = TextEditingController(text: '80');
  final parallel = TextEditingController(text: '90');
  final cores = TextEditingController(text: '8');

  double number(TextEditingController c, double fallback) => double.tryParse(c.text.replaceAll(',', '.')) ?? fallback;

  @override
  void dispose() {
    for (final c in [hit, miss, penalty, parallel, cores]) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amat = number(hit, 1) + (number(miss, 5) / 100) * number(penalty, 80);
    final p = number(parallel, 90) / 100;
    final n = math.max(1, number(cores, 8));
    final speedup = 1 / ((1 - p) + p / n);
    return LayoutBuilder(builder: (context, constraints) {
      final cards = [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('AMAT'), const SizedBox(height: 5), const Text('Tempo médio de acesso', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 12),
          _NumberField(label: 'Hit time (ns)', controller: hit, onChanged: () => setState(() {})),
          _NumberField(label: 'Miss rate (%)', controller: miss, onChanged: () => setState(() {})),
          _NumberField(label: 'Miss penalty (ns)', controller: penalty, onChanged: () => setState(() {})),
          CodeBox(code: 'AMAT = ${amat.toStringAsFixed(2)} ns', copyable: false),
        ])),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('Lei de Amdahl'), const SizedBox(height: 5), const Text('Speedup teórico', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 12),
          _NumberField(label: 'Paralelizável (%)', controller: parallel, onChanged: () => setState(() {})),
          _NumberField(label: 'Cores', controller: cores, onChanged: () => setState(() {})),
          CodeBox(code: 'Speedup ≈ ${speedup.toStringAsFixed(2)}×', copyable: false),
        ])),
      ];
      return constraints.maxWidth > 760 ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: cards[0]), const SizedBox(width: 12), Expanded(child: cards[1])]) : Column(children: [cards[0], const SizedBox(height: 12), cards[1]]);
    });
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.label, required this.controller, required this.onChanged});
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(controller: controller, keyboardType: TextInputType.number, onChanged: (_) => onChanged(), decoration: InputDecoration(labelText: label)),
      );
}

class _LabTabs extends StatelessWidget {
  const _LabTabs({required this.labels, required this.icons, required this.selected, required this.onChanged});
  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: List.generate(labels.length, (i) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: i == selected ? FilledButton.icon(onPressed: () => onChanged(i), icon: Icon(icons[i], size: 18), label: Text(labels[i])) : OutlinedButton.icon(onPressed: () => onChanged(i), icon: Icon(icons[i], size: 18), label: Text(labels[i])),
        ))),
      );
}
