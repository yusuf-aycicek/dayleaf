"""Reads and writes assets/content/*.json in the house layout, and merges
translations into them.

    python tools/content/content_io.py merge <category> <file.tsv>
    python tools/content/content_io.py dump <category> [lang ...]
    python tools/content/content_io.py add <category> <file.txt>
    python tools/content/content_io.py format

merge: <file.tsv> has a header line `id<TAB>lang<TAB>field...` and one line
per item and language, e.g. `git_0001<TAB>es<TAB>Muestra...<TAB>Úsalo...`.
Fields are the localized fields of the category (meaning and example for
words; text and detail otherwise). Existing values are overwritten.

dump: prints the items of a category, one per line, with the English (or
the word's own language) source of each localized field, for translating.

add: appends new items. <file.txt> holds one block per item: a line
`@<TAB>id[<TAB>key=value...]` (scalars such as level, word, pos, term),
then one line per language `lang<TAB>field<TAB>field` with the category's
localized fields (meaning and example for words, text and detail
otherwise). `-` leaves a field out in that language. For words, put the
word's own language first so its example leads.

format: rewrites every content file in the house layout (stable key and
language order, one localized field per line).
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONTENT = ROOT / 'assets' / 'content'

LANGS = ['en', 'tr', 'es', 'de', 'fr', 'pt', 'it', 'id']
LOCALIZED = ('meaning', 'example', 'text', 'detail')
SCALARS = ('id', 'level', 'word', 'syllables', 'ipa', 'pos', 'article', 'gender', 'term', 'isPremium')


def load(category):
    return json.loads((CONTENT / f'{category}.json').read_text(encoding='utf-8'))


def _ordered(values, first=None):
    order = ([first] if first else []) + [l for l in LANGS if l != first]
    out = {l: values[l] for l in order if l in values}
    out.update({k: v for k, v in values.items() if k not in out})
    return out


def _dumps(v):
    return json.dumps(v, ensure_ascii=False)


def save(category, data):
    word_lang = None
    lines = ['{',
             f'  "category": {_dumps(data["category"])},',
             f'  "kind": {_dumps(data["kind"])},',
             f'  "isPremium": {_dumps(data["isPremium"])},',
             '  "items": [']
    items = data['items']
    for i, item in enumerate(items):
        if data['kind'] == 'word' and 'example' in item:
            word_lang = next(iter(item['example']))
        head = ', '.join(f'"{k}": {_dumps(item[k])}' for k in SCALARS if k in item)
        fields = [k for k in LOCALIZED if k in item]
        body = []
        for k in fields:
            first = word_lang if k == 'example' else None
            body.append(f'      "{k}": {{ ' + ', '.join(
                f'"{l}": {_dumps(t)}' for l, t in _ordered(item[k], first).items()) + ' }')
        end = ' }' + (',' if i < len(items) - 1 else '')
        lines.append(f'    {{ {head},')
        lines.append(',\n'.join(body) + end)
    lines += ['  ]', '}', '']
    (CONTENT / f'{category}.json').write_text('\n'.join(lines), encoding='utf-8', newline='\n')


def merge(category, tsv):
    data = load(category)
    by_id = {it['id']: it for it in data['items']}
    rows = Path(tsv).read_text(encoding='utf-8').splitlines()
    header = rows[0].split('\t')
    assert header[:2] == ['id', 'lang'], header
    fields = header[2:]
    count = 0
    for n, row in enumerate(rows[1:], 2):
        if not row.strip():
            continue
        cells = row.split('\t')
        assert len(cells) == len(header), f'line {n}: {len(cells)} cells, expected {len(header)}: {row[:80]}'
        item = by_id.get(cells[0])
        assert item is not None, f'line {n}: unknown id {cells[0]}'
        lang = cells[1]
        assert lang in LANGS, f'line {n}: unknown language {lang}'
        for field, text in zip(fields, cells[2:]):
            assert field in item, f'line {n}: {cells[0]} has no {field}'
            text = text.strip()
            assert text, f'line {n}: empty {field}'
            item[field][lang] = text
        count += 1
    save(category, data)
    print(f'{category}: merged {count} rows')


def add(category, path):
    data = load(category)
    ids = {it['id'] for it in data['items']}
    fields = ('meaning', 'example') if data['kind'] == 'word' else ('text', 'detail')
    new = []
    item = None
    for n, line in enumerate(Path(path).read_text(encoding='utf-8').splitlines(), 1):
        if not line.strip():
            continue
        cells = [c.strip() for c in line.split('\t')]
        if cells[0] == '@':
            item = {'id': cells[1]}
            assert item['id'] not in ids, f'line {n}: duplicate id {item["id"]}'
            ids.add(item['id'])
            for kv in cells[2:]:
                k, v = kv.split('=', 1)
                assert k in SCALARS, f'line {n}: unknown key {k}'
                item[k] = v
            for f in fields:
                item[f] = {}
            new.append(item)
            continue
        assert item is not None, f'line {n}: text before the first @ line'
        assert cells[0] in LANGS, f'line {n}: unknown language {cells[0]}'
        assert len(cells) == 1 + len(fields), f'line {n}: {len(cells)} cells: {line[:80]}'
        for f, text in zip(fields, cells[1:]):
            assert text, f'line {n}: empty {f}'
            if text != '-':
                item[f][cells[0]] = text
    data['items'].extend(new)
    save(category, data)
    print(f'{category}: added {len(new)} items, now {len(data["items"])}')


def dump(category, langs):
    data = load(category)
    for it in data['items']:
        parts = [it['id']]
        for k in ('word', 'article', 'term'):
            if k in it:
                parts.append(f'{k}={it[k]}')
        for k in LOCALIZED:
            if k in it:
                src = next(iter(it[k])) if k == 'example' and data['kind'] == 'word' else 'en'
                parts.append(f'{k}[{src}]={it[k][src]}')
                for l in langs:
                    if l in it[k]:
                        parts.append(f'{k}[{l}]={it[k][l]}')
        print(' | '.join(parts))


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    cmd = sys.argv[1]
    if cmd == 'merge':
        merge(sys.argv[2], sys.argv[3])
    elif cmd == 'add':
        add(sys.argv[2], sys.argv[3])
    elif cmd == 'dump':
        dump(sys.argv[2], sys.argv[3:])
    elif cmd == 'format':
        for f in sorted(CONTENT.glob('*.json')):
            save(f.stem, load(f.stem))
    else:
        raise SystemExit(__doc__)
