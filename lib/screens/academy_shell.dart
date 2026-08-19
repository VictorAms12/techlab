import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../data/course_repository.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'tracks_screen.dart';

class AcademyShell extends StatefulWidget {
  const AcademyShell({super.key, required this.repository, required this.state});

  final CourseRepository repository;
  final AppState state;

  @override
  State<AcademyShell> createState() => _AcademyShellState();
}

class _AcademyShellState extends State<AcademyShell> {
  int index = 0;

  List<Widget> get pages => [
        HomeScreen(repository: widget.repository, state: widget.state),
        TracksScreen(repository: widget.repository, state: widget.state),
        SearchScreen(repository: widget.repository, state: widget.state),
        ProfileScreen(repository: widget.repository, state: widget.state),
      ];

  void _openSearch() {
    setState(() => index = 2);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _openSearch,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _openSearch,
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 980;
            final body = IndexedStack(index: index, children: pages);
            if (wide) {
              return Scaffold(
                body: Row(
                  children: [
                    SafeArea(
                      right: false,
                      child: Container(
                        width: 86,
                        margin: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(Icons.hub_rounded, color: Theme.of(context).colorScheme.primary),
                            ),
                            const SizedBox(height: 22),
                            Expanded(
                              child: NavigationRail(
                                backgroundColor: Colors.transparent,
                                selectedIndex: index,
                                labelType: NavigationRailLabelType.all,
                                onDestinationSelected: (value) => setState(() => index = value),
                                destinations: const [
                                  NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('Início')),
                                  NavigationRailDestination(icon: Icon(Icons.school_rounded), label: Text('Trilhas')),
                                  NavigationRailDestination(icon: Icon(Icons.search_rounded), label: Text('Buscar')),
                                  NavigationRailDestination(icon: Icon(Icons.person_rounded), label: Text('Perfil')),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Alternar tema',
                              onPressed: widget.state.toggleTheme,
                              icon: Icon(widget.state.themeMode == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    Expanded(child: body),
                  ],
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                title: const Text('TechLab Academy', style: TextStyle(fontWeight: FontWeight.w900)),
                actions: [
                  IconButton(tooltip: 'Buscar', onPressed: _openSearch, icon: const Icon(Icons.search_rounded)),
                  IconButton(
                    tooltip: 'Alternar tema',
                    onPressed: widget.state.toggleTheme,
                    icon: Icon(widget.state.themeMode == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              body: body,
              bottomNavigationBar: NavigationBar(
                selectedIndex: index,
                onDestinationSelected: (value) => setState(() => index = value),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Início'),
                  NavigationDestination(icon: Icon(Icons.school_rounded), label: 'Trilhas'),
                  NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Buscar'),
                  NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Perfil'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
