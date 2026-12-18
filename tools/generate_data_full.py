#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Генератор полной базы канимаций CaniMaster/Data_full.lua.

Входные файлы (wago.tools, build 9.2.7.45745):
  1. AnimKitSegment:  https://wago.tools/db2/AnimKitSegment/csv?build=9.2.7.45745
  2. Emotes:          https://wago.tools/db2/Emotes/csv?build=9.2.7.45745
  3. AnimReplacement: https://wago.tools/db2/AnimReplacement/csv?build=9.2.7.45745
  4. Имена анимаций (ID;Name):
     https://raw.githubusercontent.com/Frostshake/WMVx/master/Support%20Files/animation-names.csv

Каждый AnimKit (ParentAnimKitID), у которого есть хотя бы один сегмент с ненулевой
AnimID, превращается в запись ns.AddAnim(id, имя, категория, nil, "англ. имена").
Приоритет имён:
  1. Эмоут: первая анимация кита встречается в таблице Emotes -> «Название (/cmd)»
  2. NPC:   первая анимация кита является DstAnimID в AnimReplacement набора,
             который реально используется в CreatureDisplayInfo -> «NPC: …»
  3. Обычное автопереведённое имя анимации.
Киты, которые ничего не проигрывают (все AnimID = 0), пропускаются.
ID, уже присутствующие в CaniMaster/Data.lua (проверенная база), не трогаются.
"""
import csv
import re
import sys
from collections import defaultdict, Counter
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from anim_translate import translate, category, lua_escape

SEG_CSV = sys.argv[1] if len(sys.argv) > 1 else '/tmp/segment.csv'
EMOTES_CSV = sys.argv[2] if len(sys.argv) > 2 else '/tmp/emotes.csv'
ANIMREPL_CSV = sys.argv[3] if len(sys.argv) > 3 else '/tmp/animrepl.csv'
NAMES_CSV = sys.argv[4] if len(sys.argv) > 4 else '/tmp/wmvx_anim.csv'
DATA_LUA = 'CaniMaster/Data.lua'
OUT_LUA = 'CaniMaster/Data_full.lua'
BUILD = '9.2.7.45745'

names = {}
for line in open(NAMES_CSV, encoding='utf-8'):
    line = line.strip()
    if not line or line.lower().startswith('id;'):
        continue
    i, n = line.split(';', 1)
    names[int(i)] = n.strip()

segs = defaultdict(list)
with open(SEG_CSV, newline='', encoding='utf-8') as f:
    for row in csv.DictReader(f):
        kit = int(row['ParentAnimKitID'])
        anim = int(row['AnimID'])
        if anim != 0:
            segs[kit].append((int(row['OrderIndex']), anim))

emotes_by_anim = defaultdict(set)
with open(EMOTES_CSV, newline='', encoding='utf-8') as f:
    for row in csv.DictReader(f):
        anim = int(row['AnimID'])
        if anim <= 0:
            continue
        cmd = row['EmoteSlashCommand']
        cmd = re.sub(r'\(.*\)', '', cmd).strip().upper()
        for pref in ('ONESHOT_', 'STATE_', 'STAND_', 'ZZOLD_'):
            if cmd.startswith(pref):
                cmd = cmd[len(pref):]
        cmd = re.sub(r'_NOSOUND$', '', cmd)
        if cmd:
            emotes_by_anim[anim].add(cmd.lower())

npc_anims = set()
with open(ANIMREPL_CSV, newline='', encoding='utf-8') as f:
    for row in csv.DictReader(f):
        dst = int(row['DstAnimID'])
        if dst > 0:
            npc_anims.add(dst)

existing = set()
for m in re.finditer(r'ns\.AddAnim\(\s*(\d+)\s*,', open(DATA_LUA, encoding='utf-8').read()):
    existing.add(int(m.group(1)))
print('проверенных ID в Data.lua:', len(existing))

def kit_anims(kit):
    anims = [a for _, a in sorted(segs[kit])]
    return list(dict.fromkeys(anims))


rows = []
emote_named = 0
npc_named = 0
for kit in sorted(segs):
    if kit in existing:
        continue
    uniq = kit_anims(kit)
    primary = uniq[0]
    note_parts = []
    cat = None
    ru = None

    primary_emotes = emotes_by_anim.get(primary)
    if primary_emotes:
        cmds = sorted(primary_emotes)
        ru = translate(names.get(primary, 'Эмоут'))
        ru = '%s (эмоут: /%s)' % (ru, ', /'.join(cmds))
        cat = 'emotes'
        note_parts.append('эмоут: /' + ', /'.join(cmds))
        emote_named += 1
    elif primary in npc_anims:
        ru = 'NPC: ' + translate(names.get(primary, str(primary)))
        cat = category(names.get(primary, str(primary)))
        note_parts.append('замена анимации у NPC (AnimReplacement)')
        npc_named += 1

    if ru is None:
        primary_raw = names.get(primary, str(primary))
        ru = translate(primary_raw)
        cat = category(primary_raw)

    other_emotes = set()
    for a in uniq[1:]:
        other_emotes |= emotes_by_anim.get(a, set())
    if other_emotes:
        note_parts.append('также эмоут: /' + ', /'.join(sorted(other_emotes)))

    note = ', '.join(names.get(a, str(a)) for a in uniq[:3])
    if len(uniq) > 3:
        note += ' +'
    if note_parts:
        note = '; '.join(note_parts) + ' | ' + note

    rows.append((kit, ru, cat, note))

name_total = Counter(r[1] for r in rows)
name_seen = Counter()
final_rows = []
for kit, ru, cat, note in rows:
    name_seen[ru] += 1
    if name_total[ru] > 1:
        ru = '%s (вариант %d)' % (ru, name_seen[ru])
    final_rows.append((kit, ru, cat, note))
rows = final_rows

print('записей к добавлению:', len(rows))
print('имён от эмоутов:', emote_named, '| от NPC-замен:', npc_named)
print('уникальных названий:', len(name_total), '| с вариантами:', sum(1 for r in rows if '(вариант' in r[1]))
print('по категориям:', dict(Counter(r[2] for r in rows)))

with open(OUT_LUA, 'w', encoding='utf-8', newline='\n') as f:
    f.write('-- CaniMaster: полная база канимаций, сгенерированная из AnimKitSegment (build %s)\n' % BUILD)
    f.write('-- Имена анимаций: AnimationData (таблица WoWModelViewer / WMVx), эмоуты: db2 Emotes,\n')
    f.write('-- NPC-анимации: AnimReplacement из наборов, используемых в CreatureDisplayInfo.\n')
    f.write('-- Проверенная база из Data.lua имеет приоритет: эти ID сюда не включены.\n')
    f.write('-- Названия сгенерированы автоматически и не проверены в игре: помечайте нерабочие через меню ПКМ.\n')
    f.write('local ns = CaniMaster\n')
    for kit, ru, cat, note in rows:
        f.write('ns.AddAnim(%d, "%s", "%s", nil, "%s")\n' % (kit, lua_escape(ru), cat, lua_escape(note)))
print('файл записан:', OUT_LUA)
