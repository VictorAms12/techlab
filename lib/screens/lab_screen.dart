import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../labs/lab_router.dart';
import '../models/course.dart';

class LabScreen extends StatelessWidget {
  const LabScreen({super.key, required this.course, required this.state});
  final CourseData course;
  final AppState state;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(course.descriptor.labTitle, style: const TextStyle(fontWeight: FontWeight.w900))),
        body: CourseLabRouter(course: course, state: state),
      );
}
