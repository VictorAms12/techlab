class DeepContentBuilder {
  const DeepContentBuilder._();

  static void apply(String courseId, List<Map<String, dynamic>> modules) {
    final style = _styles[courseId] ?? _styles['it_ops']!;
    final lessons = <Map<String, dynamic>>[];

    for (final module in modules) {
      final rawLessons = module['lessons'] as List<dynamic>? ?? <dynamic>[];
      for (var i = 0; i < rawLessons.length; i++) {
        final raw = rawLessons[i];
        final lesson = raw is Map<String, dynamic> ? raw : Map<String, dynamic>.from(raw as Map);
        rawLessons[i] = lesson;
        lessons.add(lesson);
      }
    }

    for (var i = 0; i < lessons.length; i++) {
      final lesson = lessons[i];
      final previousTitle = i > 0 ? _clean(lessons[i - 1]['title']) : '';
      final nextTitle = i + 1 < lessons.length ? _clean(lessons[i + 1]['title']) : '';
      lesson['deep'] = _buildLesson(style, lesson, previousTitle, nextTitle);
    }
  }

  static Map<String, dynamic> _buildLesson(
    _CourseStyle style,
    Map<String, dynamic> lesson,
    String previousTitle,
    String nextTitle,
  ) {
    final title = _clean(lesson['title']);
    final intro = _clean(lesson['intro']);
    final objectives = _strings(lesson['objectives']);
    final tags = _strings(lesson['tags']);
    final sections = _maps(lesson['sections']);
    final flow = _strings(lesson['flow']);
    final alerts = _maps(lesson['alerts']);
    final commands = _maps(lesson['commands']);
    final lab = lesson['lab'] is Map ? Map<String, dynamic>.from(lesson['lab'] as Map) : <String, dynamic>{};
    final tasks = _strings(lab['tasks']);

    final objectiveSentence = _objectiveSentence(objectives);
    final tagSentence = _tagSentence(tags);

    final theory = <Map<String, dynamic>>[];
    for (var i = 0; i < sections.length; i++) {
      final section = sections[i];
      final sectionTitle = _clean(section['title']);
      final body = _clean(section['body']);
      theory.add({
        'title': sectionTitle,
        'body': [
          body,
          'Por que isso importa: em ${style.name}, “$sectionTitle” precisa ser conectado a $tagSentence. O objetivo não é decorar terminologia, mas reconhecer quais decisões dependem desse mecanismo, quais estados ele altera e quais consequências aparecem quando é aplicado de forma incorreta. ${objectiveSentence.isEmpty ? 'Use como critério de domínio a capacidade de explicar o mecanismo e aplicá-lo em um cenário concreto.' : 'Use como critério de domínio a capacidade de ${objectiveSentence.toLowerCase()}.'}',
          '${_variants[i % _variants.length]} ${style.professional} Ao terminar este bloco, responda três perguntas sem consultar o texto: qual problema “$sectionTitle” resolve, que informação precisa existir para ele funcionar e qual evidência indicaria que sua suposição está errada.',
        ].join('\n\n'),
      });
    }

    final internals = <Map<String, dynamic>>[];
    for (var i = 0; i < flow.length; i++) {
      final previous = i > 0 ? flow[i - 1] : 'o contexto inicial';
      final next = i + 1 < flow.length ? flow[i + 1] : 'a validação final';
      internals.add({
        'title': '${i + 1}. ${flow[i]}',
        'body': 'Execute esta etapa depois de consolidar ${previous.toLowerCase()} e antes de avançar para ${next.toLowerCase()}. O objetivo é reduzir incerteza, e não apenas avançar numa receita. ${style.internals} Identifique qual dado entra nessa etapa, qual decisão é tomada e qual saída precisa existir para o próximo passo ser justificável.',
      });
    }
    if (internals.isEmpty) {
      internals.add({'title': 'Mecanismo central', 'body': style.internals});
    }

    final workedExamples = <Map<String, dynamic>>[];
    for (final command in commands.take(4)) {
      final explanation = _clean(command['explain']);
      workedExamples.add({
        'label': _clean(command['shell']).isEmpty ? 'Exemplo' : _clean(command['shell']),
        'code': command['cmd']?.toString() ?? '',
        'explanation': '$explanation Leia o exemplo em duas passagens: primeiro identifique entradas, operadores/comandos, objetos e saída; depois altere mentalmente um parâmetro ou condição e preveja o efeito antes de executar. A meta é compreender intenção, dependências e critério de validação, não apenas reproduzir sintaxe.',
      });
    }
    if (workedExamples.isEmpty) {
      workedExamples.add({
        'label': 'EXEMPLO CONCEITUAL',
        'code': _clean(lab['scenario']).isNotEmpty ? _clean(lab['scenario']) : 'Analise um cenário envolvendo $title.',
        'explanation': 'Use o cenário como uma simulação guiada. ${style.practice} Antes de responder, separe o que é fato, o que ainda é hipótese e qual observação permitiria diferenciar duas explicações concorrentes.',
      });
    }

    final caseContext = _clean(lab['scenario']).isNotEmpty ? _clean(lab['scenario']) : 'Uma equipe precisa aplicar $title em um sistema real.';
    final caseAnalysis = 'Contexto: $caseContext Comece delimitando objetivo, estado atual e restrições. Depois percorra o fluxo da aula — ${flow.isEmpty ? 'conceito → hipótese → evidência → validação' : flow.join(' → ')}. ${style.diagnose}';
    final caseResolution = '${style.solution} ${tasks.isEmpty ? '' : 'Para este cenário, uma boa entrega também responde explicitamente: ${tasks.join('; ')}.'}';

    final mistakes = <Map<String, dynamic>>[];
    for (final alert in alerts) {
      mistakes.add({
        'title': _clean(alert['title']).isEmpty ? 'Ponto de atenção' : _clean(alert['title']),
        'body': '${_clean(alert['text'])} Transforme esse alerta em uma regra operacional: identifique quando ele se aplica, qual dano evita e qual evidência confirma que a condição realmente existe.',
      });
    }
    mistakes.addAll([
      {
        'title': 'Memorizar sem compreender o mecanismo',
        'body': 'Decorar definições de $title sem conseguir explicar entradas, estados, saídas e trade-offs produz conhecimento frágil. Refaça um exemplo mudando uma condição e preveja o resultado antes de conferir.',
      },
      {
        'title': 'Pular a validação',
        'body': '${style.diagnose} Considere a conclusão incompleta enquanto você não conseguir dizer qual evidência a confirma e qual evidência seria suficiente para derrubá-la.',
      },
    ]);

    final troubleshooting = <Map<String, dynamic>>[];
    for (var i = 0; i < flow.take(5).length; i++) {
      final relatedSection = sections.isEmpty ? title : _clean(sections[i % sections.length]['title']);
      troubleshooting.add({
        'symptom': 'Você ficou em dúvida ao executar: ${flow[i]}',
        'hypothesis': 'Pode estar faltando uma premissa, uma entrada mensurável ou a distinção entre conceito, sintoma e causa provável nessa etapa.',
        'action': 'Volte ao bloco “$relatedSection”, formule uma hipótese verificável e só avance depois de conseguir explicar o resultado esperado e o resultado que refutaria sua hipótese.',
      });
    }

    final bestPractices = <String>[
      'Explique “$title” usando um exemplo próprio antes de consultar a definição novamente.',
      style.practice,
      'Separe claramente fato observado, inferência e decisão. Essa disciplina melhora diagnóstico, projeto, programação e comunicação técnica.',
      'Estude sempre um caso normal e um caso de falha. O contraste ajuda a enxergar invariantes e limites do conceito.',
    ];

    final challengePrompt = '$caseContext\n\n${tasks.isEmpty ? 'Seu desafio é propor uma solução fundamentada para $title, incluindo critérios de validação.' : 'Seu desafio é responder sem consultar a solução: ${_numbered(tasks)}'}';
    final hints = <String>[
      'Comece pelo primeiro passo do fluxo: ${flow.isEmpty ? 'definir o problema com precisão' : flow.first}.',
      'Use os objetivos da aula como checklist: ${objectiveSentence.isEmpty ? 'explique, aplique e valide' : objectiveSentence}.',
      'Se a sua resposta não inclui como validar a conclusão, ela ainda está incompleta.',
    ];

    final solutions = <String>[];
    for (var i = 0; i < tasks.length; i++) {
      final evidence = sections.isEmpty ? intro : _clean(sections[i % sections.length]['body']);
      final firstStep = flow.isEmpty ? 'definir o problema com precisão' : flow[i < flow.length ? i : flow.length - 1];
      solutions.add('Para “${tasks[i]}”, comece por ${firstStep.toLowerCase()}. Use como evidência os princípios estudados: $evidence Depois explicite decisão e trade-off. ${style.solution} A resposta completa deve mostrar uma cadeia verificável: premissa → evidência → conclusão → validação.');
    }
    if (solutions.isEmpty) solutions.add(style.solution);

    final checkpoints = <String>[
      'Consigo explicar “$title” sem depender de uma definição decorada.',
      ...objectives.map((objective) => 'Consigo ${objective.toLowerCase()}.'),
      'Consigo reconhecer pelo menos um erro comum e propor uma forma objetiva de validação.',
    ];

    final summary = '$title conecta $tagSentence a decisões concretas. O núcleo da aula pode ser resumido como ${flow.isEmpty ? intro : flow.take(4).join(' → ')}. ${style.solution}';

    final nextConnection = nextTitle.isEmpty
        ? 'Esta é a última aula da trilha. Refaça o desafio sem consultar a solução e conecte o tema aos laboratórios e cheatsheets do curso antes de considerar o conteúdo consolidado.'
        : 'Na próxima aula, “$nextTitle”, você reutiliza este modelo e adiciona uma nova camada de complexidade. Tente identificar quais conceitos desta aula permanecem invariantes e quais passam a depender do novo tema.';

    final prerequisites = <String>[
      if (previousTitle.isNotEmpty) 'Revise a conexão com a aula anterior: $previousTitle.',
      'Consiga explicar com suas palavras os termos principais: $tagSentence.',
      'Tenha em mente um cenário real em que o tema poderia falhar, degradar desempenho ou produzir uma decisão ruim.',
    ];

    return {
      'version': 2,
      'workspace': {
        'learn': {
          'overview': '$intro\n\nNesta versão aprofundada, trate “$title” como um sistema de decisões e não como uma lista de termos. ${objectiveSentence.isEmpty ? 'Você deve sair da aula conseguindo explicar e aplicar o assunto.' : 'Você deve sair da aula conseguindo ${objectiveSentence.toLowerCase()}.'} Os conceitos-guia são $tagSentence. ${style.professional}',
          'prerequisites': prerequisites,
          'theory': theory,
        },
        'understand': {
          'mentalModel': 'Use este modelo mental: ${flow.isEmpty ? title : flow.join(' → ')}. Não leia a sequência como receita rígida; leia como um mapa de dependências. ${style.internals}',
          'internals': internals,
        },
        'apply': {
          'workedExamples': workedExamples,
          'caseStudy': {
            'title': _clean(lab['title']).isEmpty ? 'Caso aplicado: $title' : _clean(lab['title']),
            'context': caseContext,
            'analysis': caseAnalysis,
            'resolution': caseResolution,
          },
        },
        'diagnose': {
          'commonMistakes': mistakes,
          'troubleshooting': troubleshooting,
          'bestPractices': bestPractices,
        },
        'review': {
          'summary': summary,
          'checkpoints': checkpoints,
          'challenge': {
            'prompt': challengePrompt,
            'hints': hints,
            'solution': solutions,
          },
          'nextConnection': nextConnection,
        },
      },
    };
  }

  static String _numbered(List<String> items) => [for (var i = 0; i < items.length; i++) '${i + 1}) ${items[i]}'].join(' ');

  static String _objectiveSentence(List<String> items) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first;
    return '${items.take(items.length - 1).join('; ')}; e ${items.last}';
  }

  static String _tagSentence(List<String> tags) {
    if (tags.isEmpty) return 'os conceitos centrais da aula';
    if (tags.length <= 3) return tags.join(', ');
    return '${tags.take(3).join(', ')} e ${tags[3]}';
  }

  static List<String> _strings(dynamic value) => value is List ? value.map(_clean).where((item) => item.isNotEmpty).toList() : <String>[];

  static List<Map<String, dynamic>> _maps(dynamic value) {
    if (value is! List) return <Map<String, dynamic>>[];
    return value.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  }

  static String _clean(dynamic value) => (value?.toString() ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();

  static const _variants = [
    'Observe que esse conceito não vive isolado. Ele altera decisões que vêm antes e depois dele e, por isso, deve ser entendido como parte de um fluxo maior.',
    'Uma forma de testar se você realmente entendeu é explicar o mecanismo sem usar apenas a definição: diga quais estados existem, o que provoca a transição e qual evidência seria observável.',
    'Quando o tema aparece em sistemas reais, detalhes que parecem pequenos — ordem, estado, cardinalidade, latência ou responsabilidade — passam a determinar comportamento e custo.',
    'A pergunta mais produtiva não é “qual comando ou classe resolve?”, mas “qual propriedade do sistema preciso confirmar antes de escolher a ação?”.',
  ];

  static const _styles = <String, _CourseStyle>{
    'it_ops': _CourseStyle(
      name: 'operações e suporte de TI',
      professional: 'Em produção, o valor desse conhecimento aparece quando você separa sintoma de causa, coleta evidências antes de alterar o ambiente e comunica o impacto de forma que N1, N2, N3 e negócio enxerguem a mesma situação.',
      internals: 'Pense sempre em camadas: usuário e aplicação → sistema operacional → identidade → rede → serviço → infraestrutura. Uma hipótese boa diz em qual camada a falha provavelmente está e qual evidência poderia refutá-la.',
      practice: 'Em suporte corporativo, não basta “funcionou”. Registre estado inicial, teste, saída observada, mudança aplicada, validação com o usuário e plano de retorno caso o sintoma reapareça.',
      diagnose: 'Evite troubleshooting aleatório. Comece pelo escopo do impacto, compare um caso saudável com um afetado, reduza variáveis e só depois altere configuração ou reinicie componentes.',
      solution: 'Uma resposta profissional combina impacto, evidências, hipótese, teste de menor risco, critério de sucesso e registro do que foi feito.',
    ),
    'architecture': _CourseStyle(
      name: 'arquitetura e organização de computadores',
      professional: 'Esse tema deixa de ser abstrato quando você relaciona cada conceito a latência, throughput, paralelismo, consumo de energia e caminho dos dados. Isso explica por que máquinas com números parecidos podem se comportar de maneira muito diferente.',
      internals: 'Raciocine do software para o silício e de volta: instruções geram acessos a registradores e memória; caches escondem latência; controladores e barramentos transportam dados; energia e temperatura condicionam desempenho sustentado.',
      practice: 'Sempre que possível, transforme teoria em medida: ciclos, hit rate, largura de banda, latência, IPC, CPI, ocupação, temperatura ou tempo total. Arquitetura fica clara quando grandezas recebem números.',
      diagnose: 'Não atribua gargalo a um componente apenas por utilização alta ou clock baixo. Compare workload, dependências, caminho de memória, espera por E/S e limites térmicos antes de concluir.',
      solution: 'Uma solução técnica forte explica o caminho dos dados, identifica o recurso limitante, estima o impacto e propõe uma mudança coerente com a carga de trabalho.',
    ),
    'database': _CourseStyle(
      name: 'engenharia e administração de bancos de dados',
      professional: 'Em banco de dados, decisões locais têm efeitos sistêmicos: um índice acelera leitura mas aumenta escrita; uma transação protege consistência mas pode elevar contenção; uma modelagem simples hoje pode limitar consultas e manutenção amanhã.',
      internals: 'Pense em duas visões ao mesmo tempo: lógica — tabelas, relações, consultas e regras — e física — páginas, buffers, logs, índices, locks e I/O. Performance e confiabilidade nascem da interação entre as duas.',
      practice: 'Nunca avalie uma consulta apenas pelo SQL “bonito”. Observe cardinalidade, seletividade, plano de execução, volume lido, concorrência e custo de manutenção das estruturas auxiliares.',
      diagnose: 'Antes de otimizar, reproduza, meça e identifique a operação dominante. Mudanças sem baseline podem esconder regressões, mover o gargalo ou melhorar um caso enquanto pioram outro mais importante.',
      solution: 'Uma resposta profissional explicita requisitos de consistência, padrão de acesso, volume, concorrência, plano de execução e trade-offs antes de recomendar schema, índice ou arquitetura.',
    ),
    'java_poo': _CourseStyle(
      name: 'Java e orientação a objetos',
      professional: 'POO útil não é decorar encapsulamento, herança e polimorfismo. É modelar responsabilidades, contratos e dependências para que o código seja legível, testável e modificável sem espalhar impacto por todo o sistema.',
      internals: 'Separe compilação de runtime. Tipos estáticos restringem o que pode ser chamado; objetos reais carregam estado e comportamento; a JVM gerencia carregamento, memória e despacho conforme as regras da linguagem.',
      practice: 'Ao ler Java, acompanhe três coisas: quem possui a responsabilidade, qual contrato o chamador conhece e qual objeto concreto executa o comportamento. Essa leitura revela acoplamento e oportunidades de abstração.',
      diagnose: 'Evite corrigir design apenas adicionando herança, interfaces ou padrões. Primeiro identifique a mudança que o sistema precisa suportar e a responsabilidade que está no lugar errado.',
      solution: 'Uma solução orientada a objetos forte minimiza conhecimento desnecessário entre classes, explicita invariantes, usa contratos pequenos e preserva testabilidade.',
    ),
    'java_ds': _CourseStyle(
      name: 'estruturas de dados e algoritmos em Java',
      professional: 'A melhor estrutura não é a mais sofisticada; é a que combina com as operações dominantes. Busca, inserção, remoção, ordenação, memória e padrão de acesso determinam a escolha.',
      internals: 'Analise cada estrutura como um conjunto de invariantes. O algoritmo funciona porque certas propriedades permanecem verdadeiras após cada operação. Entender essas propriedades é mais útil do que memorizar código.',
      practice: 'Para cada algoritmo, simule entradas pequenas à mão, conte operações relevantes e depois considere como o custo cresce. Em Java, complemente Big-O com alocações, locality, boxing e comportamento das Collections.',
      diagnose: 'Não use Big-O como única medida. Duas soluções O(n) podem ter custos muito diferentes; uma solução teoricamente melhor pode perder em entradas pequenas ou por overhead de memória.',
      solution: 'Uma resposta sólida declara as operações mais frequentes, a complexidade esperada, o uso de memória, as invariantes e o motivo de a estrutura escolhida atender melhor ao cenário.',
    ),
  };
}

class _CourseStyle {
  const _CourseStyle({
    required this.name,
    required this.professional,
    required this.internals,
    required this.practice,
    required this.diagnose,
    required this.solution,
  });

  final String name;
  final String professional;
  final String internals;
  final String practice;
  final String diagnose;
  final String solution;
}
