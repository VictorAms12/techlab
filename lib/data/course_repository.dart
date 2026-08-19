import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/course.dart';
import 'deep_content_builder.dart';

class CourseRepository {
  CourseRepository._(this.courses);

  final List<CourseData> courses;

  static Future<CourseRepository> load() async {
    final courses = <CourseData>[];
    for (final id in ['it_ops', 'architecture', 'database', 'java_poo', 'java_ds']) {
      courses.add(await _loadCourse(id));
    }
    return CourseRepository._(courses);
  }

  CourseData byId(String id) => courses.firstWhere((course) => course.descriptor.id == id);

  int get totalLessons => courses.fold(0, (sum, course) => sum + course.lessonCount);
  int get totalQuizQuestions => courses.fold(0, (sum, course) => sum + course.quizCount);
  int get totalReferences => courses.fold(0, (sum, course) => sum + course.references.length);

  List<SearchHit> search(String rawQuery) {
    final query = _normalize(rawQuery);
    if (query.length < 2) return const [];
    final hits = <SearchHit>[];

    bool matches(dynamic value) => _normalize(value?.toString() ?? '').contains(query);

    for (final course in courses) {
      final descriptor = course.descriptor;
      if (matches(descriptor.title) || matches(descriptor.hero) || matches(descriptor.heroText)) {
        hits.add(SearchHit(courseId: descriptor.id, type: 'Curso', title: descriptor.title, subtitle: descriptor.hero));
      }

      for (final lesson in course.lessons) {
        final searchable = <dynamic>[
          lesson['id'], lesson['title'], lesson['intro'], lesson['difficulty'],
          ...(lesson['tags'] as List<dynamic>? ?? const []),
          ...(lesson['objectives'] as List<dynamic>? ?? const []),
          ...(lesson['flow'] as List<dynamic>? ?? const []),
          for (final section in (lesson['sections'] as List<dynamic>? ?? const [])) ...[(section as Map)['title'], section['body']],
          for (final command in (lesson['commands'] as List<dynamic>? ?? const [])) ...[(command as Map)['cmd'], command['explain']],
          ..._collectText(lesson['deep']),
        ];
        if (searchable.any(matches)) {
          hits.add(SearchHit(courseId: descriptor.id, type: 'Aula', title: '${lesson['id']} · ${lesson['title']}', subtitle: descriptor.shortTitle, lessonId: lesson['id']?.toString()));
        }
      }

      for (final reference in course.references) {
        if ([reference['term'], reference['detail'], reference['example'], reference['category']].any(matches)) {
          hits.add(SearchHit(courseId: descriptor.id, type: 'Cheatsheet', title: reference['term']?.toString() ?? 'Referência', subtitle: '${reference['category'] ?? ''} · ${reference['detail'] ?? ''}'));
        }
      }

      for (final entry in course.terminalCommands.entries) {
        if (matches(entry.key) || matches(entry.value)) {
          hits.add(SearchHit(courseId: descriptor.id, type: 'CLI', title: entry.key, subtitle: entry.value.split('\n').first));
        }
      }

      for (final ticket in course.tickets) {
        if ([ticket['id'], ticket['title'], ticket['description'], ticket['explanation']].any(matches)) {
          hits.add(SearchHit(courseId: descriptor.id, type: 'Ticket', title: '${ticket['id']} · ${ticket['title']}', subtitle: '${ticket['level']} · ${ticket['priority']}'));
        }
      }
    }
    return hits.take(80).toList();
  }

  static Future<CourseData> _loadCourse(String id) async {
    final base = 'assets/data/$id';
    final modules = <Map<String, dynamic>>[];
    for (var i = 1; i <= 3; i++) {
      modules.add(await _singleMap('$base/curriculum_$i.json'));
    }
    DeepContentBuilder.apply(id, modules);

    final quizzesRaw = await _map('$base/quizzes.json');
    final quizzes = <String, List<Map<String, dynamic>>>{};
    for (final entry in quizzesRaw.entries) {
      quizzes[entry.key] = (entry.value as List<dynamic>).map((item) => Map<String, dynamic>.from(item as Map)).toList();
    }

    if (id == 'it_ops') {
      final runbooks = await _list('$base/runbooks.json');
      final commandsRaw = await _map('$base/terminalCommands.json');
      final commands = commandsRaw.map((key, value) => MapEntry(key, value.toString()));
      final tickets = await _list('$base/tickets.json');
      return CourseData(descriptor: _itOpsDescriptor, modules: modules, quizzes: quizzes, references: runbooks, terminalCommands: commands, tickets: tickets);
    }

    final config = await _map('$base/config.json');
    final references = await _list('$base/references.json');
    return CourseData(
      descriptor: CourseDescriptor(
        id: id,
        title: config['shortTitle']?.toString() ?? id,
        shortTitle: config['shortTitle']?.toString() ?? id,
        levelLine: config['levelLine']?.toString() ?? '',
        eyebrow: config['eyebrow']?.toString() ?? '',
        hero: config['hero']?.toString() ?? '',
        heroText: config['heroText']?.toString() ?? '',
        searchPlaceholder: config['searchPlaceholder']?.toString() ?? 'Buscar...',
        labTitle: config['labTitle']?.toString() ?? 'Laboratório',
        labText: config['labText']?.toString() ?? '',
        labDisclaimer: config['labDisclaimer']?.toString() ?? '',
      ),
      modules: modules,
      quizzes: quizzes,
      references: references,
    );
  }

  static List<String> _collectText(dynamic value) {
    final out = <String>[];
    void visit(dynamic node) {
      if (node == null) return;
      if (node is String || node is num || node is bool) {
        out.add(node.toString());
      } else if (node is Map) {
        for (final entry in node.entries) { visit(entry.key); visit(entry.value); }
      } else if (node is Iterable) {
        for (final item in node) { visit(item); }
      }
    }
    visit(value);
    return out;
  }

  static Future<List<Map<String, dynamic>>> _list(String asset) async {
    final raw = await rootBundle.loadString(asset);
    return (jsonDecode(raw) as List<dynamic>).map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<Map<String, dynamic>> _singleMap(String asset) async {
    final raw = await rootBundle.loadString(asset);
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  static Future<Map<String, dynamic>> _map(String asset) async {
    final raw = await rootBundle.loadString(asset);
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  static String _normalize(String value) {
    const withAccent = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const withoutAccent = 'aaaaaeeeeiiiiooooouuuuc';
    var out = value.toLowerCase();
    for (var i = 0; i < withAccent.length; i++) { out = out.replaceAll(withAccent[i], withoutAccent[i]); }
    return out;
  }
}

const _itOpsDescriptor = CourseDescriptor(
  id: 'it_ops',
  title: 'IT Ops Masterclass — N1 | N2 | N3',
  shortTitle: 'IT Ops Masterclass',
  levelLine: 'N1 · N2 · N3',
  eyebrow: 'Suporte de TI · ITSM · Infraestrutura · Cloud',
  hero: 'Da primeira triagem ao N3: aprenda suporte, infraestrutura e operações praticando como em ambiente corporativo.',
  heroText: 'ITIL, Windows, Active Directory, redes, PowerShell, Linux, segurança, virtualização, cloud, backup, SIEM e crises Sev-1 em uma trilha completa com terminal e simulador ITSM.',
  searchPlaceholder: 'Buscar erro, BSOD, comando, DNS, AD, ticket...',
  labTitle: 'ITSM & CLI Lab',
  labText: 'Resolva tickets N1/N2/N3, colete evidências e pratique comandos em um terminal educacional seguro.',
  labDisclaimer: 'O terminal e os tickets são simulações. Nenhum comando é executado no dispositivo e nenhum ambiente real é alterado.',
);
