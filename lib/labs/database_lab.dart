import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/common.dart';

class DatabaseLab extends StatefulWidget {
  const DatabaseLab({super.key, required this.state});
  final AppState state;

  @override
  State<DatabaseLab> createState() => _DatabaseLabState();
}

class _DatabaseLabState extends State<DatabaseLab> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _TabButton(label: 'SQL Lab', icon: Icons.storage_rounded, selected: tab == 0, onTap: () => setState(() => tab = 0)),
            _TabButton(label: 'EXPLAIN Lab', icon: Icons.speed_rounded, selected: tab == 1, onTap: () => setState(() => tab = 1)),
            _TabButton(label: 'Transações', icon: Icons.account_tree_rounded, selected: tab == 2, onTap: () => setState(() => tab = 2)),
            _TabButton(label: 'Normalização', icon: Icons.schema_rounded, selected: tab == 3, onTap: () => setState(() => tab = 3)),
          ]),
        ),
        const SizedBox(height: 14),
        switch (tab) {
          0 => _SqlLab(state: widget.state),
          1 => const _PlanLab(),
          2 => _TransactionLab(state: widget.state),
          _ => _NormalizeLab(state: widget.state),
        },
      ]);
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.icon, required this.selected, required this.onTap});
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

const _clientes = [
  {'id': 1, 'nome': 'Ana Lima', 'cidade': 'Araguaína', 'ativo': true},
  {'id': 2, 'nome': 'Bruno Reis', 'cidade': 'Palmas', 'ativo': true},
  {'id': 3, 'nome': 'Carla Sousa', 'cidade': 'Araguaína', 'ativo': false},
  {'id': 4, 'nome': 'Diego Alves', 'cidade': 'Gurupi', 'ativo': true},
  {'id': 5, 'nome': 'Eva Martins', 'cidade': 'Palmas', 'ativo': true},
];
const _produtos = [
  {'id': 1, 'nome': 'SSD NVMe 1TB', 'preco': 429.9, 'estoque': 12},
  {'id': 2, 'nome': 'Memória 16GB', 'preco': 289.5, 'estoque': 24},
  {'id': 3, 'nome': 'Monitor 24', 'preco': 799.0, 'estoque': 5},
  {'id': 4, 'nome': 'Teclado Mecânico', 'preco': 239.9, 'estoque': 0},
];
const _pedidos = [
  {'id': 101, 'cliente_id': 1, 'total': 719.4, 'status': 'pago', 'criado_em': '2026-08-12'},
  {'id': 102, 'cliente_id': 2, 'total': 799.0, 'status': 'pago', 'criado_em': '2026-08-13'},
  {'id': 103, 'cliente_id': 1, 'total': 239.9, 'status': 'pendente', 'criado_em': '2026-08-15'},
  {'id': 104, 'cliente_id': 5, 'total': 1008.4, 'status': 'pago', 'criado_em': '2026-08-17'},
  {'id': 105, 'cliente_id': 2, 'total': 429.9, 'status': 'cancelado', 'criado_em': '2026-08-18'},
];

const _examples = [
  ['Clientes ativos', 'SELECT id, nome, cidade FROM clientes WHERE ativo = true ORDER BY nome;'],
  ['Pedidos da Ana', 'SELECT * FROM pedidos WHERE cliente_id = 1 ORDER BY criado_em DESC;'],
  ['JOIN pedidos/clientes', 'SELECT p.id, c.nome, p.total, p.status FROM pedidos p JOIN clientes c ON c.id = p.cliente_id ORDER BY p.id;'],
  ['Total por cliente', 'SELECT c.nome, COUNT(p.id) AS pedidos, SUM(p.total) AS total FROM clientes c LEFT JOIN pedidos p ON p.cliente_id = c.id GROUP BY c.id, c.nome ORDER BY total DESC;'],
  ['Produtos em estoque', 'SELECT id, nome, preco, estoque FROM produtos WHERE estoque > 0 ORDER BY preco DESC;'],
  ['Contagem', 'SELECT COUNT(*) AS total_clientes FROM clientes;'],
];

class _SqlLab extends StatefulWidget {
  const _SqlLab({required this.state});
  final AppState state;

  @override
  State<_SqlLab> createState() => _SqlLabState();
}

class _SqlLabState extends State<_SqlLab> {
  final controller = TextEditingController(text: _examples[0][1]);
  _SqlResult result = const _SqlResult(columns: [], rows: [], message: 'Execute uma consulta.');

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void run() {
    final out = _execute(controller.text);
    setState(() => result = out);
    if (out.error == null) widget.state.awardXp(35, 'db-sql-first');
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
        final editor = Container(
          decoration: BoxDecoration(color: const Color(0xFF030811), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF1E293B))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Padding(padding: EdgeInsets.all(12), child: Text('SQL SANDBOX · dataset e-commerce', style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 12, fontWeight: FontWeight.w900))),
            const Divider(height: 1, color: Color(0xFF1E293B)),
            TextField(
              controller: controller,
              minLines: 7,
              maxLines: 12,
              style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA7F3D0), height: 1.5),
              decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(14)),
            ),
            const Divider(height: 1, color: Color(0xFF1E293B)),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Wrap(spacing: 7, runSpacing: 7, children: [
                FilledButton.icon(onPressed: run, icon: const Icon(Icons.play_arrow_rounded), label: const Text('Executar')),
                ..._examples.map((e) => OutlinedButton(onPressed: () => setState(() => controller.text = e[1]), child: Text(e[0], style: const TextStyle(fontSize: 10)))),
              ]),
            ),
          ]),
        );
        final output = SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Kicker('Resultado'),
            const SizedBox(height: 10),
            if (result.error != null)
              Text(result.error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w800))
            else if (result.rows.isEmpty)
              Text(result.message)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: result.columns.map((c) => DataColumn(label: Text(c, style: const TextStyle(fontWeight: FontWeight.w900)))).toList(),
                  rows: result.rows.map((row) => DataRow(cells: result.columns.map((c) => DataCell(Text('${row[c] ?? 'NULL'}', style: const TextStyle(fontFamily: 'monospace')))).toList())).toList(),
                ),
              ),
            const Divider(height: 26),
            Text(result.message, style: Theme.of(context).textTheme.bodySmall),
          ]),
        );
        return constraints.maxWidth >= 900 ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: editor), const SizedBox(width: 12), Expanded(child: output)]) : Column(children: [editor, const SizedBox(height: 12), output]);
      });
}

class _SqlResult {
  const _SqlResult({required this.columns, required this.rows, required this.message, this.error});
  final List<String> columns;
  final List<Map<String, dynamic>> rows;
  final String message;
  final String? error;
}

_SqlResult _execute(String raw) {
  final normalized = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  final low = normalized.toLowerCase();
  if (!low.startsWith('select')) return const _SqlResult(columns: [], rows: [], message: '', error: 'Este laboratório aceita somente SELECT. Use um SGBD real para DDL/DML.');

  if (low.contains('join clientes') || low.contains('join pedidos')) {
    if (low.contains('group by')) {
      final rows = _clientes.map((c) {
        final ps = _pedidos.where((p) => p['cliente_id'] == c['id']).toList();
        final total = ps.fold<double>(0, (sum, p) => sum + (p['total'] as num).toDouble());
        return {'nome': c['nome'], 'pedidos': ps.length, 'total': double.parse(total.toStringAsFixed(2))};
      }).toList()..sort((a, b) => (b['total'] as num).compareTo(a['total'] as num));
      return _SqlResult(columns: const ['nome', 'pedidos', 'total'], rows: rows, message: '${rows.length} grupos · LEFT JOIN + GROUP BY simulado');
    }
    final rows = _pedidos.map((p) {
      final client = _clientes.firstWhere((c) => c['id'] == p['cliente_id']);
      return {'id': p['id'], 'nome': client['nome'], 'total': p['total'], 'status': p['status']};
    }).toList()..sort((a, b) => (a['id'] as num).compareTo(b['id'] as num));
    return _SqlResult(columns: const ['id', 'nome', 'total', 'status'], rows: rows, message: '${rows.length} linhas · INNER JOIN simulado');
  }

  if (low.contains('count(*)') && low.contains('from clientes')) {
    return _SqlResult(columns: const ['total_clientes'], rows: [{'total_clientes': _clientes.length}], message: '1 linha · aggregate COUNT');
  }

  List<Map<String, dynamic>> data;
  String table;
  if (low.contains('from clientes')) {
    data = _clientes.map(Map<String, dynamic>.from).toList();
    table = 'clientes';
  } else if (low.contains('from produtos')) {
    data = _produtos.map(Map<String, dynamic>.from).toList();
    table = 'produtos';
  } else if (low.contains('from pedidos')) {
    data = _pedidos.map(Map<String, dynamic>.from).toList();
    table = 'pedidos';
  } else {
    return const _SqlResult(columns: [], rows: [], message: '', error: 'Tabela não reconhecida. Use clientes, produtos ou pedidos.');
  }

  final where = RegExp(r'where (.+?)( order by| limit|;|$)', caseSensitive: false).firstMatch(normalized)?.group(1)?.toLowerCase();
  if (where != null) {
    if (RegExp(r'ativo\s*=\s*true').hasMatch(where)) {
      data = data.where((x) => x['ativo'] == true).toList();
    } else if (RegExp(r'estoque\s*>\s*0').hasMatch(where)) {
      data = data.where((x) => (x['estoque'] as num?) != null && (x['estoque'] as num) > 0).toList();
    } else if (RegExp(r'cliente_id\s*=\s*(\d+)').hasMatch(where)) {
      final id = int.parse(RegExp(r'cliente_id\s*=\s*(\d+)').firstMatch(where)!.group(1)!);
      data = data.where((x) => x['cliente_id'] == id).toList();
    } else if (RegExp(r"cidade\s*=\s*'([^']+)'").hasMatch(where)) {
      final city = RegExp(r"cidade\s*=\s*'([^']+)'").firstMatch(where)!.group(1)!;
      data = data.where((x) => x['cidade'].toString().toLowerCase() == city.toLowerCase()).toList();
    } else {
      return const _SqlResult(columns: [], rows: [], message: '', error: 'Filtro ainda não mapeado neste sandbox. Tente os exemplos fornecidos.');
    }
  }

  final order = RegExp(r'order by ([a-z_\.]+)( desc| asc)?', caseSensitive: false).firstMatch(normalized);
  if (order != null) {
    final column = order.group(1)!.split('.').last;
    final desc = (order.group(2) ?? '').trim().toLowerCase() == 'desc';
    data.sort((a, b) {
      final av = a[column];
      final bv = b[column];
      var cmp = 0;
      if (av is num && bv is num) cmp = av.compareTo(bv);
      else cmp = av.toString().compareTo(bv.toString());
      return desc ? -cmp : cmp;
    });
  }

  final limit = RegExp(r'limit (\d+)', caseSensitive: false).firstMatch(normalized);
  if (limit != null) data = data.take(int.parse(limit.group(1)!)).toList();

  final selectMatch = RegExp(r'^select (.+?) from ', caseSensitive: false).firstMatch(normalized);
  final selection = selectMatch?.group(1)?.trim() ?? '*';
  List<String> columns;
  if (selection == '*') {
    columns = data.isEmpty ? const [] : data.first.keys.toList();
  } else {
    columns = selection.split(',').map((x) {
      var part = x.trim().replaceAll(RegExp(r'\s+as\s+.*', caseSensitive: false), '');
      part = part.split('.').last;
      return part;
    }).where((c) => data.isEmpty || data.first.containsKey(c)).toList();
  }
  final rows = data.map((r) => {for (final c in columns) c: r[c]}).toList();
  return _SqlResult(columns: columns, rows: rows, message: '${rows.length} linha(s) · tabela $table · execução educacional');
}

class _PlanLab extends StatefulWidget {
  const _PlanLab();
  @override
  State<_PlanLab> createState() => _PlanLabState();
}

class _PlanLabState extends State<_PlanLab> {
  int index = 0;
  bool enabled = false;
  static const cases = [
    {'name': 'Pedidos por cliente', 'query': 'WHERE cliente_id = 42 ORDER BY criado_em DESC LIMIT 20', 'rows': '8.2M', 'without': ['Seq Scan pedido', 'Filter: cliente_id = 42', 'Sort criado_em DESC', 'Cost 0..184320'], 'index': '(cliente_id, criado_em DESC)', 'with': ['Index Scan idx_pedido_cliente_data', 'Index Cond: cliente_id = 42', 'Rows estimadas: 20', 'Cost 0.43..18.91']},
    {'name': 'Busca por status', 'query': "WHERE status = 'pago'", 'rows': '8.2M', 'without': ['Seq Scan pedido', 'Selectivity ~62%', 'Cost 0..154000'], 'index': '(status)', 'with': ['Planner ainda pode preferir Seq Scan', 'Baixa seletividade', 'Índice isolado pode não compensar']},
    {'name': 'Email único', 'query': "WHERE email = 'ana@empresa.com'", 'rows': '4.1M', 'without': ['Seq Scan cliente', 'Cost 0..72000'], 'index': 'UNIQUE(email)', 'with': ['Index Scan cliente_email_key', 'Rows estimadas: 1', 'Cost 0.43..8.45']},
  ];

  @override
  Widget build(BuildContext context) {
    final c = cases[index];
    final plan = (enabled ? c['with'] : c['without']) as List<String>;
    return SectionCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Kicker('Query planner'),
        const SizedBox(height: 4),
        Text('Compare acesso com e sem índice', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: List.generate(cases.length, (i) => i == index ? FilledButton(onPressed: () => setState(() { index = i; enabled = false; }), child: Text(cases[i]['name'] as String)) : OutlinedButton(onPressed: () => setState(() { index = i; enabled = false; }), child: Text(cases[i]['name'] as String)))),
        const SizedBox(height: 14),
        CodeBox(code: '${c['query']}\n\nLinhas: ${c['rows']}\nÍndice candidato: ${c['index']}', label: 'Consulta', copyable: false),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => setState(() => enabled = !enabled), child: Text(enabled ? 'Remover índice' : 'Criar índice candidato')),
        const SizedBox(height: 10),
        CodeBox(code: plan.join('\n'), label: enabled ? 'Plano com índice' : 'Plano base', copyable: false),
      ]),
    );
  }
}

class _TransactionLab extends StatefulWidget {
  const _TransactionLab({required this.state});
  final AppState state;
  @override
  State<_TransactionLab> createState() => _TransactionLabState();
}

class _TransactionLabState extends State<_TransactionLab> {
  int step = 0;
  static const steps = [
    ['Estado inicial', 'Estoque do produto X = 1. T1 e T2 começam quase ao mesmo tempo.'],
    ['T1 lê', 'T1 executa SELECT estoque e vê 1.'],
    ['T2 lê', 'Antes do commit de T1, T2 também vê 1.'],
    ['T1 grava', 'T1 reduz estoque para 0 e confirma a compra.'],
    ['T2 grava', 'Sem proteção adequada, T2 também reduz com base no valor antigo. O sistema pode vender duas unidades.'],
    ['Correção', 'Use UPDATE condicional atômico, lock apropriado ou estratégia do SGBD e valide rows affected.'],
  ];

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('Concorrência'),
          const SizedBox(height: 4),
          Text('Simulador de Lost Update / estoque', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Wrap(spacing: 7, runSpacing: 7, children: List.generate(steps.length, (i) => Pill('T$i · ${steps[i][0]}', icon: i < step ? Icons.check_rounded : i == step ? Icons.play_arrow_rounded : Icons.circle_outlined))),
          const SizedBox(height: 12),
          CodeBox(code: steps[step][1], label: steps[step][0], copyable: false),
          const SizedBox(height: 10),
          FilledButton(onPressed: step == steps.length - 1 ? null : () {
            final n = step + 1;
            setState(() => step = n);
            if (n == steps.length - 1) widget.state.awardXp(45, 'db-tx-lab');
          }, child: const Text('Avançar cenário')),
          if (step == steps.length - 1) ...[
            const SizedBox(height: 12),
            const CodeBox(code: 'UPDATE produto\nSET estoque = estoque - 1\nWHERE id = :id AND estoque > 0;\n\n-- sucesso somente se rows_affected = 1'),
          ],
        ]),
      );
}

class _NormalizeLab extends StatefulWidget {
  const _NormalizeLab({required this.state});
  final AppState state;
  @override
  State<_NormalizeLab> createState() => _NormalizeLabState();
}

class _NormalizeLabState extends State<_NormalizeLab> {
  int? choice;
  static const options = [
    'Manter nome_cliente e cidade_cliente em Pedido para evitar JOIN.',
    'Criar Cliente(id, nome, cidade) e manter apenas cliente_id em Pedido.',
    'Salvar todos os pedidos do cliente em uma coluna JSON dentro de Cliente.',
  ];

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Kicker('Normalização'),
          const SizedBox(height: 4),
          Text('Elimine a dependência transitiva', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          const CodeBox(code: 'Pedido(id, data, cliente_id, nome_cliente, cidade_cliente, total)', copyable: false),
          const SizedBox(height: 10),
          const Text('Nome e cidade dependem de cliente_id, não do pedido em si. Qual alteração representa melhor essa regra?', style: TextStyle(height: 1.5)),
          const SizedBox(height: 10),
          ...List.generate(options.length, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: BorderSide(color: choice == i ? (i == 1 ? Colors.green : Colors.red) : Theme.of(context).dividerColor)),
                  leading: Icon(choice == i ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded),
                  title: Text(options[i]),
                  onTap: () {
                    setState(() => choice = i);
                    if (i == 1) widget.state.awardXp(45, 'db-normalization-lab');
                  },
                ),
              )),
          if (choice != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: choice == 1 ? Colors.green.withOpacity(.09) : Colors.red.withOpacity(.09), borderRadius: BorderRadius.circular(14)),
              child: Text(choice == 1 ? 'Correto. Cliente passa a ser a fonte única do nome/cidade; Pedido referencia a identidade do cliente.' : 'Essa opção mantém redundância ou muda o modelo sem resolver a dependência funcional.', style: const TextStyle(height: 1.5)),
            ),
        ]),
      );
}
