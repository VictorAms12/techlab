import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/course.dart';
import '../widgets/common.dart';
import 'architecture_lab.dart';
import 'database_lab.dart';
import 'it_ops_lab.dart';
import 'java_ds_lab.dart';
import 'java_poo_lab.dart';

class CourseLabRouter extends StatelessWidget {
  const CourseLabRouter({super.key, required this.course, required this.state});
  final CourseData course;
  final AppState state;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SectionCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Kicker(course.descriptor.labTitle),
              const SizedBox(height: 7),
              Text(course.descriptor.labText, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.45)),
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.shield_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(course.descriptor.labDisclaimer, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5))),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          switch (course.descriptor.id) {
            'it_ops' => ItOpsLab(course: course, state: state),
            'architecture' => ArchitectureLab(state: state),
            'database' => DatabaseLab(state: state),
            'java_poo' => JavaPooLab(state: state),
            'java_ds' => JavaDsLab(state: state),
            _ => const EmptyHint('Laboratório não mapeado.'),
          },
          const SizedBox(height: 40),
        ],
      );
}
