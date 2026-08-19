import 'package:flutter/material.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'data/course_repository.dart';
import 'screens/academy_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await CourseRepository.load();
  final state = await AppState.load();
  runApp(TechLabAcademy(repository: repository, state: state));
}

class TechLabAcademy extends StatelessWidget {
  const TechLabAcademy({super.key, required this.repository, required this.state});

  final CourseRepository repository;
  final AppState state;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: state,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TechLab Academy',
          theme: AcademyTheme.light(),
          darkTheme: AcademyTheme.dark(),
          themeMode: state.themeMode,
          home: AcademyShell(repository: repository, state: state),
        ),
      );
}
