# TechLab Academy — Flutter

Aplicativo Flutter único e responsivo que consolida as cinco plataformas de estudo:

1. **IT Ops Masterclass — N1 | N2 | N3**
2. **Architecture Masterclass**
3. **Database Masterclass**
4. **Java POO Masterclass**
5. **Java Data Structures Masterclass**

O conteúdo original foi preservado em assets JSON e os recursos interativos foram reimplementados nativamente em Flutter para mobile e desktop.

## O que está incluído

- 88 aulas completas em 15 módulos.
- 120 perguntas de quiz com feedback explicado.
- 126 entradas de cheatsheet/runbook/referência.
- 9 tickets ITSM simulados.
- 20 respostas/comandos do terminal IT Ops.
- 18 ferramentas de laboratório interativas.
- Busca universal (`Ctrl+K` / `Cmd+K`).
- Progresso, XP, streak, badges e melhores notas persistidos localmente.
- Dark mode e Light mode.
- Interface adaptativa para Android/iOS, Web e desktop.

### Laboratórios

**IT Ops:** Terminal CLI PowerShell/CMD/Bash + Simulador de Tickets N1/N2/N3.

**Arquitetura:** Conversor binário/decimal/hex, Fetch–Decode–Execute Stepper, cache direct-mapped e calculadoras AMAT/Amdahl.

**Banco de Dados:** SQL Sandbox, EXPLAIN/indexes, concorrência/Lost Update e normalização.

**Java POO:** Object Inspector, dispatch polimórfico, List/Set/Map e Stream Pipeline.

**Estruturas de Dados:** Stack/Queue, Bubble Sort Stepper, BST e BFS/DFS.

## GitHub Actions

O workflow `.github/workflows/flutter-builds.yml` executa auditoria de conteúdo, `flutter analyze`, testes e gera artefatos para:

- Android: APK + AAB
- Web
- Windows Desktop
- Linux Desktop
- macOS
- iOS sem assinatura (`--no-codesign`)

Ele roda em pushes e pull requests para `main`, em tags `v*` e manualmente por `workflow_dispatch`. Os artefatos ficam disponíveis na execução do GitHub Actions por 14 dias. Para distribuir iOS como IPA/TestFlight/App Store ainda é necessário configurar certificados e provisioning profiles da Apple.

## Preparar as plataformas Flutter

O ambiente em que este pacote foi gerado não possui o Flutter SDK instalado, então os runners nativos (`android/`, `windows/`, etc.) não foram fabricados aqui. O código Flutter, os assets e os scripts de bootstrap estão prontos.

### Windows / PowerShell

```powershell
cd techlab_academy
powershell -ExecutionPolicy Bypass -File .\tool\bootstrap_platforms.ps1
```

### Linux/macOS

```bash
cd techlab_academy
./tool/bootstrap_platforms.sh
```

O script:

1. preserva `lib/`, `assets/` e a configuração do projeto;
2. executa `flutter create` para Android, iOS, Web, Windows, Linux e macOS;
3. restaura a aplicação Masterclass;
4. executa `flutter pub get`.

## Executar

### Android

```bash
flutter devices
flutter run -d <id-do-android>
```

### Windows

```powershell
flutter run -d windows
```

### Web

```bash
flutter run -d chrome
```

### Linux

```bash
flutter run -d linux
```

## Build

```bash
flutter build apk --release
flutter build appbundle --release
flutter build windows --release
flutter build web --release
```

No macOS também é possível usar `flutter build ios` e `flutter build macos` com o toolchain da Apple configurado.

## Validar o conteúdo sem Flutter

Se houver Python 3 instalado:

```bash
python tool/verify_content.py
```

Saída esperada:

```text
OK — conteúdo completo: 5 cursos, 15 módulos, 88 aulas e 120 questões.
```

## Estrutura

```text
techlab_academy/
├─ lib/
│  ├─ core/              # tema, estado e metadados das trilhas
│  ├─ data/              # carregamento dos assets
│  ├─ labs/              # 5 conjuntos de laboratórios
│  ├─ models/            # modelos de conteúdo
│  ├─ screens/           # home, cursos, aulas, busca, quizzes, perfil
│  └─ widgets/           # componentes reutilizáveis
├─ assets/data/
│  ├─ it_ops/
│  ├─ architecture/
│  ├─ database/
│  ├─ java_poo/
│  └─ java_ds/
├─ tool/
│  ├─ bootstrap_platforms.ps1
│  ├─ bootstrap_platforms.sh
│  └─ verify_content.py
├─ PORTING_AUDIT.md
└─ pubspec.yaml
```

## Persistência

O app usa `shared_preferences`. São salvos localmente:

- tema;
- XP;
- streak;
- estado de cada aula;
- melhores notas dos quizzes;
- eventos que já concederam XP.

Nada do terminal/SQL Lab executa comandos reais no dispositivo. Os ambientes são simuladores educacionais.
