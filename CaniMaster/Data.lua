local ns = CaniMaster

ns.SUBCATEGORIES = {
    { id = "combat",  name = "Бой и оружие",  color = { 0.90, 0.30, 0.25 } },
    { id = "stances", name = "Стойки и позы", color = { 0.60, 0.40, 0.85 } },
    { id = "sitting", name = "Сидя и лёжа",   color = { 0.40, 0.70, 0.95 } },
    { id = "walk",    name = "Походки и бег", color = { 0.40, 0.80, 0.40 } },
    { id = "dance",   name = "Танцы",         color = { 1.00, 0.60, 0.20 } },
    { id = "emotes",  name = "Эмоции и жесты", color = { 0.95, 0.50, 0.65 } },
    { id = "social",  name = "Социальные",    color = { 0.90, 0.75, 0.35 } },
    { id = "misc",    name = "Разное",        color = { 0.65, 0.65, 0.70 } },
    { id = "mine",    name = "Мои канимации", color = { 0.30, 0.85, 0.75 } },
    { id = "favorites", name = "Избранные",   color = { 1.00, 0.84, 0.30 } },
}

ns.RACES = {
    { key = "Human",        name = "Человек" },
    { key = "Orc",          name = "Орк" },
    { key = "Dwarf",        name = "Дворф" },
    { key = "NightElf",     name = "Ночной эльф" },
    { key = "Scourge",      name = "Нежить" },
    { key = "Tauren",       name = "Таурен" },
    { key = "Gnome",        name = "Гном" },
    { key = "Troll",        name = "Тролль" },
    { key = "Goblin",       name = "Гоблин" },
    { key = "BloodElf",     name = "Эльф крови" },
    { key = "Draenei",      name = "Дреней" },
    { key = "Worgen",       name = "Ворген" },
    { key = "Pandaren",     name = "Пандарен" },
    { key = "Nightborne",   name = "Ночнорождённый" },
    { key = "ZandalariTroll", name = "Зандалар" },
    { key = "KulTiran",     name = "Кул-тирасец" },
    { key = "Vulpera",      name = "Вульпера" },
    { key = "Mechagnome",   name = "Механогном" },
}

ns.AnimDB = {}

local raceKeySet = {}
for _, r in ipairs(ns.RACES) do
    raceKeySet[r.key] = true
end

function ns.AddAnim(id, name, cat, races, note)
    id = tonumber(id)
    if not id then
        error("CaniMaster.AddAnim: неверный id: " .. tostring(id))
    end
    if not name or name == "" then
        error("CaniMaster.AddAnim: пустое название у id " .. id)
    end
    local entry = ns.AnimDB[id]
    if not entry then
        entry = { id = id, cats = {}, raceNames = {} }
        ns.AnimDB[id] = entry
    end
    entry.cats[#entry.cats + 1] = cat
    entry.name = entry.name or name
    if races then
        for _, r in ipairs(races) do
            entry.raceNames[r] = name
        end
    end
    if note then
        entry.note = note
    end
    return entry
end

function ns.AddRaceName(id, raceKey, name)
    local entry = ns.AnimDB[tonumber(id)]
    if entry then
        entry.raceNames[raceKey] = name
    end
end

function ns.FindAnim(id)
    return ns.AnimDB[tonumber(id)]
end

function ns.SubcategoryById(catId)
    for _, c in ipairs(ns.SUBCATEGORIES) do
        if c.id == catId then
            return c
        end
    end
    return nil
end

function ns.RaceByKey(key)
    for _, r in ipairs(ns.RACES) do
        if r.key == key then
            return r
        end
    end
    return nil
end

function ns.IsFavorite(id)
    return CaniCharDB and CaniCharDB[id] == true
end

function ns.ToggleFavorite(id)
    if ns.IsFavorite(id) then
        CaniCharDB[id] = nil
        return false
    else
        CaniCharDB[id] = true
        return true
    end
end

function ns.IsRaceHidden(raceKey, id)
    return CaniDB ~= nil
        and CaniDB.RaceHidden ~= nil
        and CaniDB.RaceHidden[raceKey] ~= nil
        and CaniDB.RaceHidden[raceKey][id] == true
end

function ns.ToggleRaceHidden(raceKey, id)
    if not CaniDB then return false end
    CaniDB.RaceHidden = CaniDB.RaceHidden or {}
    CaniDB.RaceHidden[raceKey] = CaniDB.RaceHidden[raceKey] or {}
    if CaniDB.RaceHidden[raceKey][id] then
        CaniDB.RaceHidden[raceKey][id] = nil
        return false
    end
    CaniDB.RaceHidden[raceKey][id] = true
    return true
end

function ns.ResolveName(entry, raceKey)
    if not entry then return "???" end
    raceKey = raceKey or "default"
    local override = CaniDB and CaniDB.AnimOverrides and CaniDB.AnimOverrides[entry.id]
    if override then
        if override[raceKey] then
            return override[raceKey]
        end
        if override["default"] then
            return override["default"]
        end
    end
    if raceKey ~= "default" and entry.raceNames[raceKey] then
        return entry.raceNames[raceKey]
    end
    return entry.name
end

function ns.IsCustom(id)
    return CaniUserButtonsDB and CaniUserButtonsDB[id] ~= nil
end

ns.AddAnim(349,   "Забавный танец на ходу",                "dance")
ns.AddAnim(833,   "Приседание-танец «шалопай»",            "dance")
ns.AddAnim(1013,  "Демонстративная походка",               "walk")
ns.AddAnim(2106,  "Злобная походка (нагнувшись)",          "walk")
ns.AddAnim(3412,  "Отказ: негодующий шаг",                 "walk")
ns.AddAnim(15026, "Дразнящая походка",                     "walk")
ns.AddAnim(15041, "Отряхивающаяся походка",                "walk")
ns.AddAnim(15348, "Походка с руками на поясе",             "walk", { "Human" })
ns.AddAnim(15787, "Флекс с оружием на ходу",               "walk", { "Human" })
ns.AddAnim(16105, "Недоумённая походка («Что?!»)",         "walk")
ns.AddAnim(13573, "Застенчивая походка",                   "walk")
ns.AddAnim(15158, "Бег на месте",                          "walk")

ns.AddAnim(1001,  "Стойка перед ударом",                   "stances")
ns.AddAnim(1032,  "Руки за голову",                        "stances")
ns.AddAnim(1100,  "Стойка кунг-фу",                        "stances")
ns.AddAnim(1973,  "Стойка с двуручным оружием",            "stances")
ns.AddAnim(2010,  "Опирание с прямым взглядом",            "stances")
ns.AddAnim(3831,  "Стойка с оружием: верхняя защита",      "stances")
ns.AddAnim(4329,  "Руки за спиной",                        "stances", { "NightElf", "BloodElf" })
ns.AddAnim(6310,  "Важная персона (рука за спиной)",       "stances")
ns.AddAnim(8626,  "Стойка прерывания каста",               "stances")
ns.AddAnim(13579, "Крутая стойка (страж)",                 "stances")
ns.AddAnim(15013, "Героическая стойка (со щитом)",         "stances")
ns.AddAnim(15151, "Стойка классического фехтования",       "stances")
ns.AddAnim(17018, "Руки в стороны (позирование)",         "stances")
ns.AddAnim(12897, "Кокетливая стойка",                     "stances")
ns.AddAnim(13462, "Хм! (рука за спиной, рука у рта)",       "stances")
ns.AddAnim(3612,  "Опирание (странное)",                   "stances")
ns.AddAnim(16903, "Опирание (ещё один вариант)",          "stances")
ns.AddAnim(23345, "Руки под грудью (жен.)",                "stances", { "Human" })
ns.AddAnim(1072,  "Стойка «дальний клинок» (жен.)",        "stances", { "Human" })
ns.AddAnim(7237,  "Стойка «плуг» (жен.)",                  "stances", { "Human" })
ns.AddAnim(1954,  "Стойка «крыша» #1 (жен.)",              "stances", { "Human" })
ns.AddAnim(3348,  "Стойка «крыша» #2 (жен.)",              "stances", { "Human" })
ns.AddAnim(5944,  "Стойка «крыша» #3 (жен.)",              "stances", { "Human" })
ns.AddAnim(12728, "Рука на боку (жен.)",                   "stances", { "BloodElf" })
ns.AddAnim(23244, "Стойка Артаса (укол, статика)",         "stances")
ns.AddAnim(13695, "Фехтовальная стойка",                    "stances")

ns.AddAnim(1210,  "Сидя (для эльфиек)",                    "sitting", { "NightElf", "BloodElf" })
ns.AddAnim(1283,  "Сидя (необычная поза)",                 "sitting")
ns.AddAnim(1621,  "Сидя (романтик-глупик)",                "sitting")
ns.AddAnim(3402,  "Сидя с выставленным оружием",           "sitting")
ns.AddAnim(4613,  "Сидя за щитом",                         "sitting")
ns.AddAnim(4717,  "Присед не до конца",                    "sitting")
ns.AddAnim(15100, "Провокационная поза сидя",              "sitting")
ns.AddAnim(15353, "Сидя-рыдалка",                          "sitting")
ns.AddAnim(16010, "Сидя и ноет",                           "sitting")
ns.AddAnim(5017,  "Пафосная сидячая поза",                 "sitting")

ns.AddAnim(2055,  "Блок (рукопашный)",                     "combat")
ns.AddAnim(2108,  "Хват правой рукой",                     "combat")
ns.AddAnim(2212,  "Серия ударов монаха",                   "combat")
ns.AddAnim(4196,  "Пара хуков",                            "combat")
ns.AddAnim(5184,  "Медленный взмах оружием",               "combat")
ns.AddAnim(5257,  "Медленный удар офхендом (щитом)",       "combat")
ns.AddAnim(8434,  "Готовность к бою (с рычанием)",         "combat")
ns.AddAnim(8487,  "Хай-кик",                               "combat")
ns.AddAnim(8489,  "Хай-кик (обратный)",                    "combat")
ns.AddAnim(8593,  "Выпад с оружием",                       "combat")
ns.AddAnim(8645,  "Выпад монаха",                          "combat")
ns.AddAnim(8647,  "Толчок плечом",                         "combat")
ns.AddAnim(10188, "Лук: изготовка и натяжение",            "combat")
ns.AddAnim(13111, "Лук: натяжение (вариант 2)",            "combat")
ns.AddAnim(15024, "Удар оружием сбоку",                    "combat")
ns.AddAnim(15073, "Фехтование / указать рукой",            "combat")
ns.AddAnim(15080, "Финт с клинком",                        "combat")
ns.AddAnim(15156, "Комбо фехтования",                      "combat")
ns.AddAnim(15216, "Двуручный хват",                        "combat")
ns.AddAnim(15067, "Оружие на плечо",                       "combat")
ns.AddAnim(2462,  "Финт с уколом",                         "combat", { "Human" })
ns.AddAnim(7158,  "Комбо разных атак",                     "combat")
ns.AddAnim(13226, "Старт каста",                           "combat")
ns.AddAnim(13605, "Уклонение",                             "combat")
ns.AddAnim(17002, "Каст (эффектный) #1",                   "combat")
ns.AddAnim(17003, "Каст (эффектный) #2",                   "combat")

ns.AddAnim(1220,  "Протянуть ладонь",                      "emotes")
ns.AddAnim(1315,  "Спрятать что-то в руках",               "emotes")
ns.AddAnim(2296,  "Сложенные ладони (молитва)",            "emotes")
ns.AddAnim(3123,  "Руки вверх! Сдаюсь!",                   "emotes")
ns.AddAnim(3306,  "Щепотка",                               "emotes")
ns.AddAnim(3355,  "Благословение (рука вверх)",            "emotes")
ns.AddAnim(3805,  "Ладони-лодочка над головой",            "emotes")
ns.AddAnim(4563,  "Говорить, рука к голове",               "emotes")
ns.AddAnim(4634,  "Наклон с закрытыми глазами",            "emotes")
ns.AddAnim(4912,  "Толкнуть / потрогать",                  "emotes")
ns.AddAnim(4919,  "Ткнуть рукой в сторону",                "emotes")
ns.AddAnim(5005,  "Унылый поклон",                         "emotes")
ns.AddAnim(5020,  "Застенчивость",                         "emotes")
ns.AddAnim(5515,  "Угроза кулаком",                        "emotes")
ns.AddAnim(6358,  "Держать кулак перед собой",             "emotes")
ns.AddAnim(6363,  "Ладонь перед собой (левая)",            "emotes")
ns.AddAnim(6724,  "Ткнуть слева",                          "emotes")
ns.AddAnim(6856,  "Фейспалм",                              "emotes")
ns.AddAnim(11253, "Руки к горлу, к подбородку",            "emotes")
ns.AddAnim(13121, "Фейспалм (вариант 2)",                  "emotes")
ns.AddAnim(13506, "«Ты только посмотри на это!»",          "emotes")
ns.AddAnim(13507, "«Ты только посмотри на это!» (WTF)",    "emotes")
ns.AddAnim(13510, "«Э, слыш! Иди сюда»",                   "emotes")
ns.AddAnim(15148, "Отдать честь",                          "emotes")
ns.AddAnim(15195, "Левая рука в сторону",                  "emotes")
ns.AddAnim(15221, "Правая рука в сторону",                 "emotes")
ns.AddAnim(15438, "Руки в стороны (человек)",              "emotes", { "Human" })
ns.AddAnim(15512, "Поправить шляпку",                      "emotes")
ns.AddAnim(2002,  "Угроза («Как вмажу!»)",                 "emotes")
ns.AddAnim(15244, "Рыдалка",                               "emotes")
ns.AddAnim(15590, "«Чо?!» (WTF)",                          "emotes")
ns.AddAnim(20909, "Рука-«пистолет» вверх",                 "emotes")
ns.AddAnim(4038,  "Орать (рот на полную)",                 "emotes")

ns.AddAnim(3343,  "Обнимашки",                             "social")
ns.AddAnim(1243,  "Танец твист",                           "dance")
ns.AddAnim(11240, "Медленный танец",                       "dance")
ns.AddAnim(2000,  "Низкий флекс (присед)",                 "dance")
ns.AddAnim(2906,  "Прыжки на месте",                       "dance")
ns.AddAnim(13228, "Присед-танец",                          "dance")
ns.AddAnim(10061, "Смешной танец-дразнилка",               "dance")
ns.AddAnim(6222,  "Поза суккуба",                          "dance")

ns.AddAnim(1296,  "Эльф крови смотрит вниз",               "misc", { "BloodElf" })
ns.AddAnim(1815,  "Спящее лицо",                           "misc")
ns.AddAnim(1821,  "Пафосная гримаса",                      "misc")
ns.AddAnim(2004,  "Упасть и заснуть",                      "misc")
ns.AddAnim(2023,  "Смешной припадок на ходу",              "misc")
ns.AddAnim(2044,  "Бурение небес",                         "misc")
ns.AddAnim(2052,  "Быстрое падение («смерть»)",            "misc")
ns.AddAnim(3033,  "Отжимания",                             "misc")
ns.AddAnim(3210,  "Левитация",                             "misc")
ns.AddAnim(3662,  "Тряска",                                "misc")
ns.AddAnim(4293,  "Полулёжа на спине («за рулём»)",        "misc")
ns.AddAnim(5898,  "Нырок (плотный полёт)",                 "misc")
ns.AddAnim(7009,  "Свернуться в клубок",                   "misc")
ns.AddAnim(7036,  "Клубок-скрутка",                        "misc")
ns.AddAnim(7689,  "Дикая тряска",                          "misc")
ns.AddAnim(11664, "Крепкий сон",                           "misc")
ns.AddAnim(13260, "Дзен-медитация",                        "misc")
ns.AddAnim(15536, "Испуганная походка",                    "walk")
ns.AddAnim(15548, "Связанные руки и ноги",                 "misc")
ns.AddAnim(15571, "Поза Йорика",                           "misc")
ns.AddAnim(16468, "Походка Артаса",                        "walk")
ns.AddAnim(17348, "Походка с рукой на поясе",              "walk")
ns.AddAnim(22119, "Шаг с указанием рукой",                 "walk")
ns.AddAnim(5080,  "Сальто назад",                          "misc")
ns.AddAnim(5188,  "Сальто вперёд",                         "misc")
