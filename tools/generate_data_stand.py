#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Генератор CaniMaster/Data_stand.lua — все сырые анимации AnimationData для .mod standstate.

Вход:
  1. Emotes.lua серверного аддона (AviHelper.EmoteList) — его ID исключаются:
     они уже проверены сервером и доступны в его аддоне.
  2. AnimationData CSV (wago.tools, build 9.2.7.45745)
  3. Имена анимаций (ID;Name) WMVx

Запуск: python3 tools/generate_data_stand.py <Emotes.lua> <AnimationData.csv> <names.csv>
"""
import csv
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from anim_translate import translate, lua_escape

SRC = sys.argv[1] if len(sys.argv) > 1 else '/tmp/agent-files/session-uploads-87176bb1/01a289c5-94f9-72dd-bff6-0342eb270cc3/Emotes.lua'
ANIMDATA_CSV = sys.argv[2] if len(sys.argv) > 2 else '/tmp/animdata.csv'
NAMES_CSV = sys.argv[3] if len(sys.argv) > 3 else '/tmp/wmvx_anim.csv'
OUT = 'CaniMaster/Data_stand.lua'
BUILD = '9.2.7.45745'

server_ids = set()
src = open(SRC, encoding='utf-8').read()
m = re.search(r'AviHelper\.EmoteList\s*=\s*\{(.*?)\n\}', src, re.S)
if m:
    for row in re.findall(r'\{\d+\s*,\s*(\d+)\s*,', m.group(1)):
        server_ids.add(int(row[0]) if False else int(row))
print('ID из серверного аддона (исключены):', len(server_ids))

names = {}
for line in open(NAMES_CSV, encoding='utf-8'):
    line = line.strip()
    if not line or line.lower().startswith('id;'):
        continue
    i, n = line.split(';', 1)
    names[int(i)] = n.strip()

anim_ids = []
for row in csv.DictReader(open(ANIMDATA_CSV, encoding='utf-8')):
    anim_ids.append(int(row['ID']))
anim_ids.sort()

rows = []
no_name = 0
for anim_id in anim_ids:
    if anim_id in server_ids:
        continue
    raw = names.get(anim_id)
    if raw:
        ru = translate(raw)
    else:
        ru = 'Поза %d' % anim_id
        no_name += 1
    rows.append((anim_id, ru, raw or ''))

print('всего AnimationData:', len(anim_ids), '| в CaniMaster:', len(rows), '| без имён:', no_name)

with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
    f.write('-- CaniMaster: позы .mod standstate — сырые анимации AnimationData (build %s).\n' % BUILD)
    f.write('-- Команда: .mod standstate <ID>. Названия автопереведены, НЕ проверены в игре.\n')
    f.write('-- ID из списка серверного аддона (AviHelper.EmoteList) исключены: они проверены\n')
    f.write('-- сервером и доступны в его аддоне; переименования хранятся в CaniDB.StandOverrides.\n')
    f.write('local ns = CaniMaster\n')
    f.write('ns.StandSkip = {\n')
    for anim_id in sorted(server_ids):
        f.write('    [%d] = true,\n' % anim_id)
    f.write('}\n')
    for anim_id, ru, raw in rows:
        note = raw or ('Поза %d' % anim_id)
        f.write('ns.AddStandState(%d, "%s", "%s")\n' % (anim_id, lua_escape(ru), lua_escape(note)))
print('файл записан:', OUT)
