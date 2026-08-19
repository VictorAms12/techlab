#!/usr/bin/env python3
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'assets' / 'data'
EXPECTED = {
    'it_ops': {'modules': 3, 'lessons': 19, 'quiz_questions': 24, 'references': 39, 'tickets': 9, 'terminal_commands': 20},
    'architecture': {'modules': 3, 'lessons': 15, 'quiz_questions': 24, 'references': 18},
    'database': {'modules': 3, 'lessons': 18, 'quiz_questions': 24, 'references': 25},
    'java_poo': {'modules': 3, 'lessons': 18, 'quiz_questions': 24, 'references': 20},
    'java_ds': {'modules': 3, 'lessons': 18, 'quiz_questions': 24, 'references': 24},
}

for course, expected in EXPECTED.items():
    base = DATA / course
    split = [base / f'curriculum_{i}.json' for i in range(1, 4)]
    if all(path.exists() for path in split):
        curriculum = [json.loads(path.read_text(encoding='utf-8')) for path in split]
    else:
        curriculum = json.loads((base / 'curriculum.json').read_text(encoding='utf-8'))
    quizzes = json.loads((base / 'quizzes.json').read_text(encoding='utf-8'))
    reference_name = 'runbooks.json' if course == 'it_ops' else 'references.json'
    references = json.loads((base / reference_name).read_text(encoding='utf-8'))
    actual = {'modules': len(curriculum), 'lessons': sum(len(m['lessons']) for m in curriculum), 'quiz_questions': sum(len(items) for items in quizzes.values()), 'references': len(references)}
    if course == 'it_ops':
        actual['tickets'] = len(json.loads((base / 'tickets.json').read_text(encoding='utf-8')))
        actual['terminal_commands'] = len(json.loads((base / 'terminalCommands.json').read_text(encoding='utf-8')))
    assert actual == expected, f'{course}: esperado {expected}, obtido {actual}'
    for module in curriculum:
        assert module.get('lessons'), f'{course}/{module.get("id")}: módulo sem aulas'
        for lesson in module['lessons']:
            for key in ('id', 'title', 'difficulty', 'minutes', 'tags', 'objectives', 'intro', 'sections', 'flow', 'alerts', 'commands', 'lab'):
                assert key in lesson, f'{course}/{lesson.get("id")}: chave ausente {key}'
print('OK — conteúdo completo: 5 cursos, 15 módulos, 88 aulas e 120 questões.')
