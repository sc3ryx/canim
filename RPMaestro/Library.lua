local ns = RPMaestro

local categories = {
    { id = "battle",    name = "Битва" },
    { id = "dark",      name = "Тёмная" },
    { id = "scary",     name = "Страшная" },
    { id = "epic",      name = "Эпичная" },
    { id = "tavern",    name = "Таверна" },
    { id = "sad",       name = "Грустная" },
    { id = "nature",    name = "Природа" },
    { id = "mystery",   name = "Таинственная" },
    { id = "romance",   name = "Романтика" },
    { id = "city",      name = "Город" },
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
