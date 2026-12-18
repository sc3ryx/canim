#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Генератор CaniMaster/Data_stand.lua из аддона сервера (AviHelper.EmoteList).

Вход: lua-файл серверного аддона с таблицей вида
  { <порядок>, <ID анимации>, "ENG_NAME", "Русское название", 0, X }
Команда на сервере: .mod standstate [ID].

Запуск: python3 tools/generate_data_stand.py <Emotes.lua>
"""
import re
import sys

SRC = sys.argv[1] if len(sys.argv) > 1 else '/tmp/agent-files/session-uploads-87176bb1/01a289c5-94f9-72dd-bff6-0342eb270cc3/Emotes.lua'
OUT = 'CaniMaster/Data_stand.lua'

src = open(SRC, encoding='utf-8').read()
m = re.search(r'AviHelper\.EmoteList\s*=\s*\{(.*?)\n\}', src, re.S)
if not m:
    raise SystemExit('таблица AviHelper.EmoteList не найдена')

rows = re.findall(r'\{(\d+)\s*,\s*(\d+)\s*,\s*"([^"]*)"\s*,\s*"([^"]*)"', m.group(1))

entries = {}
dupes = []
for _, anim_id, eng, ru in rows:
    anim_id = int(anim_id)
    ru = ru.strip() or eng.strip() or ('Поза %d' % anim_id)
    if anim_id in entries:
        dupes.append(anim_id)
        continue
    entries[anim_id] = (ru, eng.strip())

print('записей в исходнике:', len(rows), '| уникальных ID:', len(entries), '| дубликатов пропущено:', len(dupes), dupes)


def lua_escape(s):
    return s.replace('\\', '\\\\').replace('"', '\\"')


with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
    f.write('-- CaniMaster: позы .mod standstate, импортированные из аддона сервера (AviHelper.EmoteList).\n')
    f.write('-- ID — сырые анимации AnimationData, команда: .mod standstate [ID].\n')
    f.write('-- Список проверен сервером; переименования хранятся в CaniDB.StandOverrides.\n')
    f.write('local ns = CaniMaster\n')
    for anim_id in sorted(entries):
        ru, eng = entries[anim_id]
        f.write('ns.AddStandState(%d, "%s", "%s")\n' % (anim_id, lua_escape(ru), lua_escape(eng)))
print('файл записан:', OUT)
