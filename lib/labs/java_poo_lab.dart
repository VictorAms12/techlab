import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/common.dart';

class JavaPooLab extends StatefulWidget {
  const JavaPooLab({super.key, required this.state});
  final AppState state;

  @override
  State<JavaPooLab> createState() => _JavaPooLabState();
}

class _JavaPooLabState extends State<JavaPooLab> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _Tab(label: 'Object Inspector', icon: Icons.inventory_2_rounded, selected: tab == 0, onTap: () => setState(() => tab = 0)),
            _Tab(label: 'Polimorfismo', icon: Icons.call_split_rounded, selected: tab == 1, onTap: () => setState(() => tab = 1)),
            _Tab(label: 'Collections', icon: Icons.data_array_rounded, selected: tab == 2, onTap: () => setState(() => tab = 2)),
            _Tab(label: 'Stream Pipeline', icon: Icons.play_arrow_rounded, selected: tab == 3, onTap: () => setState(() => tab = 3)),
          ]),
        ),
        const SizedBox(height: 14),
        switch (tab) {
          0 => const _ObjectLab(),
          1 => _DispatchLab(state: widget.state),
          2 => const _CollectionLab(),
          _ => _StreamLab(state: widget.state),
        },
      ]);
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: selected ? FilledButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label)) : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label)),
      );
}

class _ObjectLab extends StatefulWidget {
  const _ObjectLab();
  @override
  State<_ObjectLab> createState() => _ObjectLabState();
}

class _ObjectLabState extends State<_ObjectLab> {
  final name = TextEditingController(text: 'Ana');
  final balance = TextEditingController(text: '120');
  String objectName = 'Ana';
  double objectBalance = 120;
  String ref = '@1a2b';

  void create() {
    final random = math.Random().nextInt(0xffff).toRadixString(16).padLeft(4, '0');
    setState(() {
      objectName = name.text;
      objectBalance = double.tryParse(balance.text.replaceAll(',', '.')) ?? 0;
      ref = '@$random';
    });
  }

  @override
  void dispose() {
    name.dispose();
    balance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('Objetos e referências'),
          const SizedBox(height: 4),
          Text('Object Inspector', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text('Crie uma nova instância e observe a diferença entre referência, identidade e estado.'),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final fields = [TextField(controller: name, decoration: const InputDecoration(labelText: 'Titular')), TextField(controller: balance, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Saldo'))];
            return constraints.maxWidth > 600 ? Row(children: [Expanded(child: fields[0]), const SizedBox(width: 10), Expanded(child: fields[1])]) : Column(children: [fields[0], const SizedBox(height: 10), fields[1]]);
          }),
          const SizedBox(height: 10),
          FilledButton(onPressed: create, child: const Text('new Conta(...)')),
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _ObjectValue(label: 'referência', value: ref),
            _ObjectValue(label: 'titular', value: objectName),
            _ObjectValue(label: 'saldo', value: 'R\$ ${objectBalance.toStringAsFixed(2)}'),
          ]),
        ]),
      );
}

class _ObjectValue extends StatelessWidget {
  const _ObjectValue({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 170),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label.toUpperCase(), style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0)))]),
      );
}

class _DispatchLab extends StatefulWidget {
  const _DispatchLab({required this.state});
  final AppState state;
  @override
  State<_DispatchLab> createState() => _DispatchLabState();
}

class _DispatchLabState extends State<_DispatchLab> {
  String type = 'cachorro';
  int step = 0;
  static const stages = ['Animal ref', 'Objeto real', 'VTable/dispatch', 'Método sobrescrito'];

  @override
  Widget build(BuildContext context) {
    final code = step < 3
        ? 'Animal a = ${type == 'cachorro' ? 'new Cachorro();' : 'new Gato();'}\na.emitirSom();'
        : type == 'cachorro' ? 'Cachorro.emitirSom() → "Au"' : 'Gato.emitirSom() → "Miau"';
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kicker('Despacho dinâmico'), SizedBox(height: 4), Text('Polimorfismo passo a passo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))])),
          IconButton(onPressed: () => setState(() => step = 0), icon: const Icon(Icons.restart_alt_rounded)),
        ]),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: type,
          items: const [DropdownMenuItem(value: 'cachorro', child: Text('new Cachorro()')), DropdownMenuItem(value: 'gato', child: Text('new Gato()'))],
          onChanged: (v) => setState(() { type = v ?? 'cachorro'; step = 0; }),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 7, runSpacing: 7, children: List.generate(stages.length, (i) => Pill(stages[i], icon: i == step ? Icons.play_arrow_rounded : Icons.circle_outlined))),
        const SizedBox(height: 12),
        CodeBox(code: code, label: 'Java', copyable: false),
        const SizedBox(height: 10),
        FilledButton(onPressed: step == 3 ? null : () {
          final n = math.min(3, step + 1);
          setState(() => step = n);
          if (n == 3) widget.state.awardXp(40, 'poo-dispatch');
        }, child: const Text('Avançar')),
      ]),
    );
  }
}

class _CollectionLab extends StatefulWidget {
  const _CollectionLab();
  @override
  State<_CollectionLab> createState() => _CollectionLabState();
}

class _CollectionLabState extends State<_CollectionLab> {
  final input = TextEditingController(text: 'ana,bia,ana,carlos,bia');
  String kind = 'list';

  dynamic get output {
    final List<String> values = input.text
        .split(',')
        .map((String x) => x.trim())
        .where((String x) => x.isNotEmpty)
        .toList();
    if (kind == 'set') return values.toSet().toList();
    if (kind == 'map') {
      final counts = <String, int>{};
      for (final String x in values) {
        counts[x] = (counts[x] ?? 0) + 1;
      }
      return counts.entries.map((e) => '${e.key}=${e.value}').toList();
    }
    return values;
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('Collections Framework'),
          const SizedBox(height: 4),
          Text('List × Set × Map', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          TextField(controller: input, onChanged: (_) => setState(() {})),
          const SizedBox(height: 10),
          SegmentedButton<String>(segments: ['list', 'set', 'map'].map((x) => ButtonSegment(value: x, label: Text(x.toUpperCase()))).toList(), selected: {kind}, onSelectionChanged: (v) => setState(() => kind = v.first)),
          const SizedBox(height: 12),
          CodeBox(code: const JsonEncoder.withIndent('  ').convert(output), copyable: false),
        ]),
      );
}

class _StreamLab extends StatefulWidget {
  const _StreamLab({required this.state});
  final AppState state;
  @override
  State<_StreamLab> createState() => _StreamLabState();
}

class _StreamLabState extends State<_StreamLab> {
  final data = TextEditingController(text: '12,5,18,7,30,9');
  final min = TextEditingController(text: '10');

  @override
  void dispose() {
    data.dispose();
    min.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<int> nums = data.text
        .split(',')
        .map((String x) => int.tryParse(x.trim()))
        .whereType<int>()
        .toList();
    final int threshold = int.tryParse(min.text) ?? 10;
    final List<int> filtered = nums.where((int n) => n >= threshold).toList();
    final List<int> mapped = filtered.map<int>((int n) => n * 2).toList();
    final int total = mapped.fold<int>(0, (int sum, int n) => sum + n);
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('filter → map → reduce'),
        const SizedBox(height: 4),
        Text('Stream Pipeline', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        TextField(controller: data, onChanged: (_) => setState(() {}), style: const TextStyle(fontFamily: 'monospace')),
        const SizedBox(height: 10),
        TextField(controller: min, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Filtro mínimo')),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _PipelineBox(label: 'source', value: '$nums'),
          _PipelineBox(label: 'filter', value: '$filtered'),
          _PipelineBox(label: 'map ×2', value: '$mapped'),
          _PipelineBox(label: 'reduce', value: '$total'),
        ]),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: () => widget.state.awardXp(40, 'poo-stream'), child: const Text('Registrar prática +40 XP')),
      ]),
    );
  }
}

class _PipelineBox extends StatelessWidget {
  const _PipelineBox({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 150),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))), const SizedBox(height: 4), Text(value, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0)))]),
      );
}
