local ns = RPMaestro

local categories = {
    { id = "battle",    name = "Битва",         icon = "Interface\\Icons\\Ability_Warrior_BattleShout" },
    { id = "dark",      name = "Тёмная",        icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain" },
    { id = "scary",     name = "Страшная",      icon = "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01" },
    { id = "epic",      name = "Эпичная",       icon = "Interface\\Icons\\INV_Sword_39" },
    { id = "tavern",    name = "Таверна",       icon = "Interface\\Icons\\INV_Drink_04" },
    { id = "sad",       name = "Грустная",      icon = "Interface\\Icons\\INV_Misc_Gift_01" },
    { id = "nature",    name = "Природа",       icon = "Interface\\Icons\\Spell_Nature_HealingTouch" },
    { id = "mystery",   name = "Таинственная",  icon = "Interface\\Icons\\Spell_Arcane_StarFire" },
    { id = "romance",   name = "Романтика",     icon = "Interface\\Icons\\INV_Misc_Flower_02" },
    { id = "city",      name = "Город",         icon = "Interface\\Icons\\INV_Misc_Map_01" },
}

ns.Categories = {}

local categoryById = {}

function ns.AddCategory(id, name, icon)
    if categoryById[id] then
        return categoryById[id]
    end
    local cat = { id = id, name = name or id, icon = icon, tracks = {} }
    tinsert(ns.Categories, cat)
    categoryById[id] = cat
    return cat
end

function ns.RegisterTrack(catId, trackId, title, path)
    local cat = ns.AddCategory(catId)
    local track = {
        key = catId .. ":" .. trackId,
        id = trackId,
        title = title or trackId,
        path = path,
        custom = tostring(path):find("Interface\\AddOns\\RPMaestro\\Music\\", 1, true) ~= nil,
    }
    tinsert(cat.tracks, track)
    return track
end

for _, def in ipairs(categories) do
    ns.AddCategory(def.id, def.name, def.icon)
end

ns.RegisterTrack("sad",     "lament_highborne", "Плач высокорождённых",        "Sound\\Music\\GlueScreenMusic\\BCCredits_Lament_of_the_Highborne.mp3")
ns.RegisterTrack("nature",  "elwynn_day",       "Элвиннский лес (день)",       "Sound\\Music\\ZoneMusic\\ElwynnForest\\ElwynnForestDay01.mp3")
ns.RegisterTrack("nature",  "moonglade",        "Лунная поляна",               "Sound\\Music\\ZoneMusic\\Moonglade\\MoongladeIntro.mp3")
ns.RegisterTrack("dark",    "tirisfal",         "Тирисфальские леса",          "Sound\\Music\\ZoneMusic\\TirisfalGlades\\TirisfalGladesIntro1.mp3")
ns.RegisterTrack("dark",    "undercity",        "Подгород",                    "Sound\\Music\\ZoneMusic\\Undercity\\UndercityIntro.mp3")
ns.RegisterTrack("epic",    "durotar",          "Дуротар",                     "Sound\\Music\\ZoneMusic\\Durotar\\DurotarIntro.mp3")
ns.RegisterTrack("city",    "orgrimmar",        "Оргриммар",                   "Sound\\Music\\ZoneMusic\\Orgrimmar\\OrgrimmarIntro.mp3")
ns.RegisterTrack("city",    "stormwind",        "Штормград",                   "Sound\\Music\\ZoneMusic\\StormWind\\StormwindIntro.mp3")
ns.RegisterTrack("city",    "ironforge",        "Стальгорн",                   "Sound\\Music\\ZoneMusic\\IronForge\\IronForgeIntro.mp3")
ns.RegisterTrack("tavern",  "tavern_dwarf",     "Таверна дварфов",             "Sound\\Music\\ZoneMusic\\TavernDwarf\\TavernDwarfIntro.mp3")
