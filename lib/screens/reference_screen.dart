import 'package:flutter/material.dart';

import '../models/course.dart';
import '../widgets/common.dart';

class ReferenceScreen extends StatefulWidget {
  const ReferenceScreen({super.key, required this.course});
  final CourseData course;

  @override
  State<ReferenceScreen> createState() => _ReferenceScreenState();
}

class _ReferenceScreenState extends State<ReferenceScreen> {
  final controller = TextEditingController();
  String query = '';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase().trim();
    final refs = widget.course.references.where((r) {
      if (q.isEmpty) return true;
      return [r['category'], r['term'], r['detail'], r['example'], r['tags']]
          .map((x) => x?.toString().toLowerCase() ?? '')
          .any((x) => x.contains(q));
    }).toList();
    final categories = refs.map((r) => r['category']?.toString() ?? 'Referência').toSet().length;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Kicker('Consulta rápida'),
        const SizedBox(height: 6),
        Text(widget.course.descriptor.id == 'it_ops' ? 'Runbooks & Cheatsheets' : 'Cheatsheets & Referências', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('${widget.course.references.length} entradas · $categories categorias'),
        const SizedBox(height: 14),
        TextField(
          controller: controller,
          onChanged: (value) => setState(() => query = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Pesquisar comando, conceito, fórmula, código...'),
        ),
        const SizedBox(height: 14),
        if (refs.isEmpty)
          const EmptyHint('Nenhuma referência encontrada.')
        else
          ...refs.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Kicker(r['category']?.toString() ?? 'Referência'),
                        const SizedBox(height: 4),
                        Text(r['term']?.toString() ?? '', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      ])),
                      if (r['tags'] is List)
                        Pill(((r['tags'] as List).take(2)).join(' · ')),
                    ]),
                    const SizedBox(height: 8),
                    Text(r['detail']?.toString() ?? '', style: const TextStyle(height: 1.55)),
                    if ((r['example']?.toString() ?? '').isNotEmpty) ...[
                      const SizedBox(height: 10),
                      CodeBox(code: r['example'].toString(), label: 'Exemplo'),
                    ],
                  ]),
                ),
              )),
        const SizedBox(height: 28),
      ],
    );
  }
}
