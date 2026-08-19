# Auditoria de Consolidação — TechLab Academy Flutter

Esta versão foi criada a partir dos cinco projetos Masterclass originais. O conteúdo curricular foi exportado dos módulos JavaScript originais diretamente para JSON, evitando reescrita manual das aulas.

## Inventário preservado

| Masterclass | Módulos | Aulas | Questões | Referências | Recursos exclusivos |
|---|---:|---:|---:|---:|---|
| IT Ops Masterclass | 3 | 19 | 24 | 39 | 9 tickets ITSM + 20 comandos CLI simulados |
| Architecture Masterclass | 3 | 15 | 24 | 18 | Conversor, CPU Stepper, Cache Lab, AMAT/Amdahl |
| Database Masterclass | 3 | 18 | 24 | 25 | SQL Lab, EXPLAIN, Transações, Normalização |
| Java POO Masterclass | 3 | 18 | 24 | 20 | Object Inspector, Dispatch, Collections, Streams |
| Java Data Structures | 3 | 18 | 24 | 24 | Stack/Queue, Sorting, BST, BFS/DFS |
| **Total** | **15** | **88** | **120** | **126** | **18 ferramentas/labs interativos** |

## Recursos unificados

- Dark/Light mode.
- Navegação responsiva: `NavigationBar` no mobile e `NavigationRail` no desktop.
- Busca global em aulas, seções, comandos, cheatsheets, tickets e terminal.
- Atalho `Ctrl+K` / `Cmd+K` no desktop.
- Progresso por aula: não iniciada, em andamento, concluída.
- XP global, streak diário, pontuação de quizzes e conquistas.
- Persistência local via `shared_preferences`.
- Filtros de Teoria Profunda, Comandos CLI, Casos/Labs e acesso direto a Quizzes.
- Botão de copiar em comandos e exemplos.
- Playground de cada trilha acessível pela própria Masterclass e a partir das aulas.
- Layout de leitura otimizado para mobile e desktop.

## Preservação adicional

Os dados-fonte dos cinco Masterclass foram convertidos e auditados para os assets Flutter. Os ZIPs redundantes dos projetos anteriores não são versionados no repositório para evitar duplicação; a auditoria abaixo garante a preservação do conteúdo migrado.

O arquivo `assets/data/content_manifest.json` registra contagens e hashes SHA-256 dos arquivos JSON consolidados. O script `tool/verify_content.py` valida as contagens e as chaves obrigatórias das aulas.

## Validações executadas nesta entrega

1. Importação dos módulos JavaScript originais e comparação profunda (`JSON.stringify`) contra cada asset JSON convertido: **todos os 21 arquivos de dados comparados sem divergência**.
2. `tool/verify_content.py`: **OK** para 5 cursos, 15 módulos, 88 aulas e 120 questões.
3. Validação estrutural dos arquivos Dart: delimitadores e strings balanceados em todos os arquivos de `lib/`.
4. Busca por resíduos JSX/React dentro da implementação Flutter (`className`, `useState`, `<div`, `export const`): nenhum encontrado.

O build Flutter não foi executado neste ambiente porque o Flutter SDK não está instalado. Os scripts `tool/bootstrap_platforms.*` foram incluídos para gerar os runners de cada plataforma em uma máquina com Flutter instalado.
