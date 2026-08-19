# TechLab Academy — Learning Workspace v2

Esta revisão aprofunda a camada de aulas sem remover laboratórios, cheatsheets, quizzes, progresso, XP ou qualquer conteúdo-fonte.

## O que mudou

Cada uma das 88 aulas recebe uma camada de aprofundamento nativa em runtime e passa a ser apresentada como um **Learning Workspace** em cinco etapas:

1. **Aprender** — visão geral, pré-requisitos e teoria expandida.
2. **Entender** — modelo mental, fluxo de decisão e mecanismo interno passo a passo.
3. **Aplicar** — exemplos comentados, código/comandos, estudo de caso e acesso ao laboratório.
4. **Diagnosticar** — alertas originais, erros comuns, troubleshooting guiado e boas práticas.
5. **Revisar** — resumo, checklist de domínio, desafio, pistas, solução comentada e conexão com a próxima aula.

## Cobertura

- IT Ops: 19/19 aulas aprofundadas.
- Arquitetura de Computadores: 15/15.
- Banco de Dados: 18/18.
- Java POO: 18/18.
- Java Estruturas de Dados: 18/18.
- Total: **88/88 aulas**.

A camada aprofundada é montada nativamente em Flutter a partir do conteúdo específico de cada aula, preservando o currículo original como fonte única e acrescentando explicações, exemplos, troubleshooting e revisão guiada.

## Integridade

`test/deep_content_test.dart` reprova o CI se alguma aula não receber as cinco etapas, teoria aprofundada ou desafio com solução comentada. `tool/verify_content.py` continua validando a integridade estrutural dos 5 cursos, 15 módulos, 88 aulas e 120 questões.

`lib/data/deep_content_builder.dart` é responsável por montar a camada aprofundada em runtime a partir do conteúdo-fonte preservado.
