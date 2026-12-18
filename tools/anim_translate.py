#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Общие словари перевода и правила категоризации анимаций для генераторов CaniMaster."""

import re

W = {
    'ability': 'способность', 'air': 'воздух', 'altered': 'изменённый', 'applaud': 'аплодисменты',
    'back': 'назад', 'backward': 'назад', 'backwards': 'назад', 'barrage': 'обстрел', 'bash': 'удар',
    'battle': 'бой', 'bear': 'медведь', 'beg': 'мольба', 'big': 'большой', 'birth': 'появление',
    'bite': 'укус', 'blade': 'клинок', 'block': 'блок', 'blow': 'удар', 'bow': 'поклон',
    'breath': 'дыхание', 'cannibalize': 'каннибализм', 'carriage': 'экипаж', 'carried': 'несомый',
    'carrion': 'падаль', 'carry': 'несёт', 'cast': 'каст', 'cat': 'кошка', 'chair': 'стул',
    'channel': 'канал', 'character': 'персонаж', 'charge': 'рывок', 'cheer': 'ликование',
    'chicken': 'насмешка курицей', 'chopper': 'топор', 'cinematic': 'синематик', 'claw': 'коготь',
    'close': 'закрыть', 'closed': 'закрыт', 'combat': 'бой', 'cook': 'готовка', 'cooking': 'готовка',
    'cower': 'пригибание', 'crane': 'журавль', 'create': 'создание', 'creature': 'существо',
    'critical': 'критический', 'crossbow': 'арбалет', 'cry': 'плач', 'curse': 'проклятие',
    'custom': 'особый', 'dance': 'танец', 'dart': 'рывок', 'dash': 'рывок', 'dead': 'мёртв',
    'death': 'смерть', 'decay': 'распад', 'deflect': 'отражение', 'defense': 'защита',
    'despawn': 'исчезновение', 'despawned': 'исчез', 'destroy': 'разрушение', 'destroyed': 'разрушен',
    'directed': 'вперёд', 'dk': 'рыцарь смерти', 'dodge': 'уклонение', 'down': 'вниз',
    'drac': 'драконий', 'dragon': 'дракон', 'drink': 'питьё', 'drown': 'утопление',
    'drowned': 'утопленник', 'dru': 'друид', 'druid': 'друид', 'drum': 'барабан', 'dual': 'двойной',
    'eat': 'еда', 'eating': 'еда', 'emerge': 'выход', 'emote': 'эмоут', 'end': 'конец',
    'enter': 'вход', 'entice': 'соблазн', 'eviscerate': 'потрошение', 'exclamation': 'восклицание',
    'execute': 'добивание', 'extra': 'дополнительно', 'face': 'поворот лица', 'falconeer': 'сокольничий',
    'fall': 'падение', 'fast': 'быстро', 'fel': 'скверна', 'finish': 'завершение',
    'finishing': 'завершение', 'fire': 'огонь', 'fishing': 'рыбалка', 'fist': 'кулак', 'fists': 'кулаки',
    'flap': 'взмах крыльев', 'flex': 'хвастство', 'flight': 'полёт', 'flip': 'сальто',
    'float': 'плавает', 'fly': 'полёт', 'flying': 'полёт', 'forward': 'вперёд', 'foward': 'вперёд',
    'front': 'спереди', 'frustrated': 'досада', 'furious': 'ярость', 'glide': 'парение',
    'grab': 'захват', 'ground': 'на земле', 'haymaker': 'апперкот', 'heal': 'лечение',
    'herbalism': 'травничество', 'high': 'высоко', 'hip': 'на бедре', 'hold': 'удержание',
    'horn': 'рог', 'house': 'дом', 'hover': 'зависание', 'idle': 'покой', 'impact': 'удар',
    'joust': 'джуст', 'jump': 'прыжок', 'kick': 'пинок', 'kiss': 'поцелуй', 'kneel': 'на колени',
    'knockdown': 'сбит с ног', 'land': 'приземление', 'laugh': 'смех', 'leap': 'прыжок',
    'leave': 'уход', 'left': 'левый', 'lift': 'поднимает', 'living': 'живой', 'load': 'взводит',
    'loop': 'цикл', 'loot': 'обыскивание', 'low': 'низко', 'mag': 'маг', 'main': 'главная',
    'maul': 'дубина', 'med': 'средне', 'meditate': 'медитация', 'monk': 'монах', 'mount': 'верхом',
    'move': 'движение', 'moving': 'движение', 'mutilate': 'калечение', 'no': 'нет', 'off': 'вторая рука',
    'offense': 'нападение', 'omni': 'по кругу', 'once': 'один раз', 'open': 'открыть', 'opened': 'открыт',
    'pal': 'паладин', 'palm': 'ладонь', 'parry': 'парирование', 'passenger': 'пассажир',
    'patron': 'покровитель', 'pet': 'питомец', 'pierce': 'укол', 'pistol': 'пистолет',
    'point': 'указание', 'pose': 'поза', 'post': 'пост', 'pounce': 'прыжок-атака', 'precast': 'предкаст',
    'pri': 'жрец', 'proximity': 'вблизи', 'pull': 'тянет', 'question': 'вопрос', 'rake': 'разрез',
    'ravage': 'опустошение', 'read': 'чтение', 'ready': 'наготове', 'rebuild': 'пересборка',
    'reclined': 'откинувшись', 'refresh': 'обновление', 'release': 'освобождение', 'rifle': 'винтовка',
    'right': 'правый', 'rip': 'разрыв', 'rise': 'подъём', 'rising': 'поднимаясь', 'roar': 'рёв',
    'roll': 'кувырок', 'round': 'круг', 'rude': 'грубость', 'run': 'бег', 'rush': 'натиск',
    'salute': 'салют', 'second': 'вторая', 'self': 'себя', 'selfie': 'селфи', 'settle': 'устраивается',
    'sha': 'шаман', 'sharpen': 'поточка', 'sheath': 'в ножны', 'sheathe': 'в ножны', 'shield': 'щит',
    'ship': 'корабль', 'shot': 'выстрел', 'shout': 'крик', 'shuffle': 'шаркание', 'shy': 'стеснение',
    'sit': 'сидя', 'skinning': 'снятие шкур', 'slam': 'сокрушение', 'sleep': 'сон', 'slow': 'медленно',
    'sniff': 'принюхивание', 'spawn': 'появление', 'special': 'особый', 'spell': 'заклинание',
    'spinning': 'вращение', 'spit': 'плевок', 'sprint': 'спринт', 'stealth': 'незаметность',
    'stomp': 'топот', 'stop': 'стоп', 'storm': 'буря', 'stormstrike': 'удар бури',
    'strangulate': 'удушение', 'strike': 'удар', 'strikes': 'удары', 'strong': 'сильно',
    'stun': 'ошеломление', 'subdued': 'подчинён', 'submerge': 'погружение', 'submerged': 'под водой',
    'succubus': 'суккуб', 'summon': 'призыв', 'swap': 'смена', 'swarm': 'роёк', 'sweep': 'взмах',
    'swim': 'плавание', 'swipe': 'взмах', 'tail': 'хвост', 'take': 'берёт', 'takeoff': 'взлёт',
    'talk': 'разговор', 'target': 'цель', 'tend': 'ухаживает', 'thousand': 'тысяча', 'throw': 'бросок',
    'thrown': 'бросок', 'torpedo': 'торпеда', 'train': 'поезд', 'twist': 'поворот', 'unarmed': 'кулаками',
    'up': 'вверх', 'use': 'использование', 'vertical': 'вертикально', 'walk': 'шаг',
    'walkbackwards': 'шаг назад', 'wave': 'приветствие', 'weapon': 'оружие', 'wheel': 'колесо',
    'whirlwind': 'вихрь', 'wide': 'широко', 'wield': 'обнажает', 'wings': 'крылья', 'work': 'работа',
    'wound': 'рана', 'yes': 'да', 'attack': 'атака', 'standing': 'стоит', 'hands': 'руки',
    'art': 'арт-анимация', 'hl': 'одноручным (левая)', 'hpierce': 'укол (рука)',
    'hbig': 'большое оружие', 'hoff': 'рука свободна', 'hup': 'руки вверх', 'hfront': 'руки впереди',
    'hloose': 'руки опущены', 'hlidle': 'покой с оружием', 'loc': 'чернокнижник', 'adv': 'продвинутый',
    'glv': 'гладиатор', 'emp': 'империя', 'bar': 'бар', 'sun': 'солнце', 'server': 'серверный',
    'stocks': 'колода', 'double': 'двойной', 'barrow': 'курган', 'waguard': 'стражник',
    'wasit': 'сидит', 'wacrate': 'ящик', 'wabarrel': 'бочка', 'walean': 'опёрся', 'wasack': 'мешок',
    'wahammer': 'молот', 'wadead': 'мёртвый', 'wabound': 'связанный', 'wachant': 'читает заклинание',
    'wascrubbing': 'скребёт', 'wahang': 'висит', 'waperch': 'сидит на возвышении', 'warowing': 'гребёт',
    'wacrier': 'глашатай', 'wawheel': 'штурвал', 'wapour': 'наливает', 'wathreaten': 'угрожает',
    'wastand': 'стоит', 'wawalk': 'ходит', 'wabeggar': 'нищий', 'wacradle': 'качает люльку',
    'waboat': 'лодка', 'watrance': 'транс', 'wasummon': 'призывает', 'wacrank': 'крутит',
    'washovel': 'лопата', 'wastirring': 'мешает', 'waweapon': 'оружейник', 'wadrunk': 'пьяный',
    'wainteraction': 'взаимодействует', 'wacurious': 'рассматривает', 'wareact': 'реагирует',
    'dhblade': 'клинок ОХ', 'dhglide': 'планирование ОХ', 'dhmeteor': 'метеор ОХ',
    'fl': 'полёт', 'floff': 'полёт выключен', 'stand': 'стойка', 'hidle': 'покой',
    'wadart': 'метает', 'wablow': 'дует', 'waalert': 'настороже', 'warun': 'бежит',
    'wa': 'сцена', 'world': 'мир',
}
WEAPON = {
    '2hl': 'двуручным (с разворотом)', '2h': 'двуручным', '1h': 'одноручным',
    'unarmed': 'кулаками', 'shield': 'щитом', 'rifle': 'винтовкой', 'crossbow': 'арбалетом',
    'pistol': 'пистолетом', 'thrown': 'метательным', 'fist': 'кулаками', 'fists': 'кулаками',
    'claw': 'когтями', 'maul': 'дубиной', 'chopper': 'топором',
}
MODIFIERS = {'end', 'loop', 'start', 'once', 'up', 'down', 'in', 'out', 'off', 'both', 'fast',
             'slow', 'low', 'high', 'big', 'med', 'strong', 'left', 'right', 'vertical', 'wide'}

DROP = {'of', 'to'}

MOD_W = {'end': 'окончание', 'loop': 'цикл', 'start': 'начало', 'once': 'один раз', 'up': 'вверх',
         'down': 'вниз', 'in': 'внутрь', 'out': 'наружу', 'off': 'снятие', 'both': 'обе руки',
         'fast': 'быстро', 'slow': 'медленно', 'low': 'низко', 'high': 'высоко', 'big': 'большой',
         'med': 'средне', 'strong': 'сильно', 'left': 'левый', 'right': 'правый',
         'vertical': 'вертикально', 'wide': 'широко'}

CAT_RULES = [
    ('emotes', r'^Emote'),
    ('dance', r'^(Dance|Waggle)'),
    ('sitting', r'^(Sit|Sleep|Rest|Reclin|Meditate|Lay|Lie)'),
    ('walk', r'^(Walk|Run|Jump|Swim|Fall|Land|Turn|Hover|Glide|Fly|Flight|Leap|Sprint|Shuffle|Takeoff|Move|Swim)'),
    ('combat', r'^(Attack|Combat|Whirlwind|Kick|Parry|Block|Dodge|Deflect|Execute|Eviscerate|Mutilate|Haymaker|Slam|Maul|Swipe|Sweep|Cleave|Bash|Pounce|Ravage|Rake|Rip|Charge|Rush|Dash|Barrage|Shot|Pierce|Critical|Offense|Strike|Swarm|Grab)'),
    ('stances', r'^(Ready|Hold|Stand|Stun|Kneel|Stealth|Pose|Joust|Mount|Wield|Sheath)'),
]


def translate(raw):
    name = raw
    for code, ru in sorted(WEAPON.items(), key=lambda kv: -len(kv[0])):
        name = re.sub(r'(?<![A-Za-z])' + code + r'(?![a-z])', ru, name, flags=re.I)
    base, mods = [], []
    tokens = re.findall(r'[A-Z]+[a-z]*|[a-z]+|[0-9]+', name)
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        if tok in ('1', '2') and i + 1 < len(tokens) and tokens[i + 1].lower() in ('h', 'hl'):
            code = tok + tokens[i + 1].lower()
            tr = WEAPON.get(code)
            if tr:
                base.append(tr)
                i += 2
                continue
        i += 1
        tl = tok.lower()
        if tl in DROP:
            continue
        if tl in MODIFIERS:
            mods.append(MOD_W.get(tl, tl))
            continue
        tr = W.get(tl, tok)
        if tr:
            base.append(tr)
    out = ' '.join(base) if base else raw
    if mods:
        out += ' (' + ', '.join(dict.fromkeys(mods)) + ')'
    return out[0].upper() + out[1:]


def category(primary):
    for cat, pat in CAT_RULES:
        if re.match(pat, primary):
            return cat
    return 'misc'


def lua_escape(s):
    return s.replace('\\', '\\\\').replace('"', '\\"')
