import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/common.dart';

class JavaDsLab extends StatefulWidget {
  const JavaDsLab({super.key, required this.state});
  final AppState state;

  @override
  State<JavaDsLab> createState() => _JavaDsLabState();
}

class _JavaDsLabState extends State<JavaDsLab> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _Tab(label: 'Stack / Queue', icon: Icons.layers_rounded, selected: tab == 0, onTap: () => setState(() => tab = 0)),
            _Tab(label: 'Sorting', icon: Icons.bar_chart_rounded, selected: tab == 1, onTap: () => setState(() => tab = 1)),
            _Tab(label: 'BST', icon: Icons.park_rounded, selected: tab == 2, onTap: () => setState(() => tab = 2)),
            _Tab(label: 'BFS / DFS', icon: Icons.account_tree_rounded, selected: tab == 3, onTap: () => setState(() => tab = 3)),
          ]),
        ),
        const SizedBox(height: 14),
        switch (tab) {
          0 => const _LinearLab(),
          1 => _SortLab(state: widget.state),
          2 => _TreeLab(state: widget.state),
          _ => _GraphLab(state: widget.state),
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

class _LinearLab extends StatefulWidget {
  const _LinearLab();
  @override
  State<_LinearLab> createState() => _LinearLabState();
}

class _LinearLabState extends State<_LinearLab> {
  final items = <String>['A', 'B', 'C'];
  final value = TextEditingController(text: 'D');
  String mode = 'stack';

  @override
  void dispose() {
    value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('LIFO × FIFO'),
          const SizedBox(height: 4),
          Text('Stack / Queue Visualizer', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          SegmentedButton<String>(segments: const [ButtonSegment(value: 'stack', label: Text('STACK')), ButtonSegment(value: 'queue', label: Text('QUEUE'))], selected: {mode}, onSelectionChanged: (v) => setState(() => mode = v.first)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: value, decoration: const InputDecoration(labelText: 'Valor'))),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: () {
              if (value.text.trim().isEmpty) return;
              setState(() { items.add(value.text.trim()); value.clear(); });
            }, child: const Text('Adicionar')),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: items.isEmpty ? null : () => setState(() { if (mode == 'stack') items.removeLast(); else items.removeAt(0); }), child: Text(mode == 'stack' ? 'Pop' : 'Poll')),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(items.length, (i) {
            final marker = mode == 'stack' && i == items.length - 1 ? 'TOPO' : mode == 'queue' && i == 0 ? 'HEAD' : '';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(color: Colors.cyan.withOpacity(.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.cyan.withOpacity(.35))),
              child: Column(children: [Text(items[i], style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w900)), if (marker.isNotEmpty) Text(marker, style: const TextStyle(fontSize: 9, color: Colors.grey))]),
            );
          })),
          const SizedBox(height: 12),
          Text('Operações principais: O(1) nas extremidades usando ArrayDeque.', style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
}

class _SortLab extends StatefulWidget {
  const _SortLab({required this.state});
  final AppState state;
  @override
  State<_SortLab> createState() => _SortLabState();
}

class _SortLabState extends State<_SortLab> {
  final input = TextEditingController(text: '7,3,5,1,9,2');
  List<int> array = [7, 3, 5, 1, 9, 2];
  int pass = 0;
  int compare = 0;
  bool done = false;

  void reset() {
    final next = input.text.split(',').map((x) => int.tryParse(x.trim())).whereType<int>().toList();
    setState(() { array = next; pass = 0; compare = 0; done = next.length < 2; });
  }

  void step() {
    if (done) return;
    final next = [...array];
    var p = pass;
    var c = compare;
    if (next[c] > next[c + 1]) {
      final temp = next[c]; next[c] = next[c + 1]; next[c + 1] = temp;
    }
    c++;
    if (c >= next.length - p - 1) { p++; c = 0; }
    final finished = p >= next.length - 1;
    setState(() { array = next; pass = p; compare = c; done = finished; });
    if (finished) widget.state.awardXp(40, 'ds-sort');
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = array.isEmpty ? 1 : array.map((x) => x.abs()).fold<int>(1, (a, b) => a > b ? a : b);
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Bubble sort didático'),
        const SizedBox(height: 4),
        Text('Sorting Stepper', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: TextField(controller: input, style: const TextStyle(fontFamily: 'monospace'))), const SizedBox(width: 8), OutlinedButton(onPressed: reset, child: const Text('Reset'))]),
        const SizedBox(height: 14),
        Container(
          height: 190,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(14)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: array.map((x) {
            final height = 25 + (x.abs() / maxValue) * 125;
            return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [Container(height: height, decoration: BoxDecoration(color: Colors.cyan.withOpacity(.7), borderRadius: const BorderRadius.vertical(top: Radius.circular(6)))), const SizedBox(height: 4), Text('$x', style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 11))])));
          }).toList()),
        ),
        const SizedBox(height: 10),
        Text('Passada: ${pass + 1} · comparação: ${compare + 1} · custo didático O(n²)', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        FilledButton(onPressed: done ? null : step, child: Text(done ? 'Ordenado' : 'Próxima comparação')),
      ]),
    );
  }
}

class _TreeLab extends StatefulWidget {
  const _TreeLab({required this.state});
  final AppState state;
  @override
  State<_TreeLab> createState() => _TreeLabState();
}

class _TreeLabState extends State<_TreeLab> {
  final input = TextEditingController(text: '8,3,10,1,6,14,4,7,13');

  _Node? buildTree() {
    _Node? root;
    final values = input.text.split(',').map((x) => int.tryParse(x.trim())).whereType<int>();
    for (final v in values) {
      final node = _Node(v);
      if (root == null) { root = node; continue; }
      var current = root;
      while (true) {
        if (v < current.value) {
          if (current.left == null) { current.left = node; break; }
          current = current.left!;
        } else {
          if (current.right == null) { current.right = node; break; }
          current = current.right!;
        }
      }
    }
    return root;
  }

  List<int> inorder(_Node? n) => n == null ? [] : [...inorder(n.left), n.value, ...inorder(n.right)];

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final root = buildTree();
    final levels = <List<_Node?>>[];
    if (root != null) {
      var queue = <_Node?>[root];
      while (queue.isNotEmpty && levels.length < 5) {
        levels.add([...queue]);
        queue = queue.expand<_Node?>((n) => n == null ? [null, null] : [n.left, n.right]).toList();
        if (queue.every((n) => n == null)) break;
      }
    }
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Binary Search Tree'),
        const SizedBox(height: 4),
        Text('BST Visualizer', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        TextField(controller: input, onChanged: (_) => setState(() {}), style: const TextStyle(fontFamily: 'monospace')),
        const SizedBox(height: 14),
        ...levels.map((level) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: level.map((n) => Opacity(opacity: n == null ? 0 : 1, child: CircleAvatar(backgroundColor: Colors.green.withOpacity(.12), child: Text('${n?.value ?? 0}', style: const TextStyle(fontWeight: FontWeight.w900))))).toList()),
        )),
        const SizedBox(height: 12),
        CodeBox(code: 'in-order: ${inorder(root).join(' → ')}', copyable: false),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => widget.state.awardXp(40, 'ds-bst'), child: const Text('Registrar prática +40 XP')),
      ]),
    );
  }
}

class _Node {
  _Node(this.value);
  final int value;
  _Node? left;
  _Node? right;
}

class _GraphLab extends StatefulWidget {
  const _GraphLab({required this.state});
  final AppState state;
  @override
  State<_GraphLab> createState() => _GraphLabState();
}

class _GraphLabState extends State<_GraphLab> {
  String mode = 'bfs';
  static const graph = <String, List<String>>{'A': ['B', 'C'], 'B': ['D'], 'C': ['D', 'E'], 'D': ['F'], 'E': [], 'F': []};

  List<String> traversal() {
    final seen = <String>{};
    final out = <String>[];
    if (mode == 'bfs') {
      final queue = <String>['A'];
      seen.add('A');
      while (queue.isNotEmpty) {
        final u = queue.removeAt(0);
        out.add(u);
        for (final v in graph[u]!) {
          if (seen.add(v)) queue.add(v);
        }
      }
    } else {
      void dfs(String u) {
        seen.add(u); out.add(u);
        for (final v in graph[u]!) { if (!seen.contains(v)) dfs(v); }
      }
      dfs('A');
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final order = traversal();
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Graph traversal'),
        const SizedBox(height: 4),
        Text('BFS / DFS', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        SegmentedButton<String>(segments: const [ButtonSegment(value: 'bfs', label: Text('BFS')), ButtonSegment(value: 'dfs', label: Text('DFS'))], selected: {mode}, onSelectionChanged: (v) => setState(() => mode = v.first)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: graph.entries.map((e) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(12)), child: Text('${e.key} → [${e.value.join(', ')}]', style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0))))).toList()),
        const SizedBox(height: 12),
        Wrap(spacing: 7, runSpacing: 7, children: List.generate(order.length, (i) => Pill('${i + 1} · ${order[i]}'))),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => widget.state.awardXp(40, 'ds-graph'), child: const Text('Registrar prática +40 XP')),
      ]),
    );
  }
}
