local ns = CaniMaster

local GUIDE = table.concat({
    "|cffffd100CaniMaster v2.0|r",
    "",
    "Полная переработка аддона |cff865bf2CaniMaker 2000|r. Автор оригинальной версии — |cffffd100rersi228|r: идея и первая база канимаций. И спасибо игроку |cff88ccffEringar|r — именно он анлокнул анимационные сегменты, которые проигрываются командой |cff88ccff.cani t [id]|r.",
    "",
    "Доработал и переписал аддон: |cffffd100sc3ry|r — новый интерфейс, вкладки рас, подкатегории, поиск, избранное, скрытие нерабочих анимаций и экспорт профиля.",
    "",
    "|cffffd100Что такое канимации|r",
    "",
    "Это кусочки анимаций (AnimKit-сегменты), из которых состоят привычные эмоуты вроде /wave. На персонаже в моменте может лежать только одна такая анимация-сегмент. Многие из них кривые или смешные, но часть выводит позинг на новые высоты: активные позы, уникальные опирания, «возлежания» и так далее.",
    "",
    "Один и тот же ID на разных расах выглядит по-разному: что для человека «присесть», для эльфа может оказаться «обнять» или не сработать вовсе.",
    "",
    "|cffffd100Что нового в v2.0|r",
    "",
    "Полная база: более 19 000 канимаций, извлечённых из таблицы AnimKitSegment клиента 9.2.7 (Shadowlands) — под клиент сервера. Названия сгенерированы по официальным именам анимаций, эмоутам (db2 Emotes) и NPC-анимациям (AnimReplacement), расставлены по категориям. Названия не проверены в игре — нерабочие скрывайте через меню |cffffd100ПКМ|r, они пропадут из вкладки расы.",
    "",
    "Вкладки рас показывают только анимации, привязанные к этой расе, плюс универсальные. Подкатегория «Избранные» собирает все ваши избранные анимации. Профиль экспортирует и импортирует ваши названия и канимации.",
    "",
    "|cffffd100Как играть анимацию|r",
    "",
    "Выберите расу и подкатегорию слева, найдите анимацию в списке и нажмите |cffffd100ЛКМ|r. Повторный клик по той же анимации снимает её. |cffffd100ПКМ|r открывает меню: избранное, переименование, копирование команды, скрытие.",
    "",
    "Раздел |cffffd100Позы (.mod st)|r: сырые анимации клиента (AnimationData) для команды .mod standstate <ID>. Проверенный сервером список из 180 поз остался в аддоне сервера, остальные не проверены. Быстрый ввод из чата: |cff88ccff/cani st <id>|r.",
    "",
    "Быстрый способ: |cff88ccff/cani 349|r — проиграть анимацию по ID прямо из чата. Команды |cff88ccff/cani|r и |cff88ccff/кани|r открывают это окно.",
    "",
    "Некоторые анимации конечные: короткий удар идёт 2 секунды, второй клик его снимает, третий запускает заново.",
    "",
    "|cffffd100Как искать новые канимации самому|r",
    "",
    "1) Скачайте аддон Narcissus (для Shadowlands) и найдите эмоут, который хотите разобрать. Запомните его ID анимации (например, «SHY» — 83).",
    "",
    "2) Откройте на сайте wago.tools таблицу AnimKitSegment (клиент 9.2.7.45745) и поставьте фильтр AnimID = ваш ID.",
    "",
    "3) В столбце |cffffd100ParentAnimKitID|r будут все сегменты-кандидаты для этого эмоута — их уже немного, можно перебирать руками через .cani t.",
    "",
    "4) Понравившиеся сохраняйте: кнопка «+» в главном окне добавит канимацию в вашу библиотеку.",
    "",
    "|cffffd100Приятного позинга!|r",
}, "\n")

function ns.CreateInfoFrame()
    if _G["CaniMasterInfoFrame"] then
        return _G["CaniMasterInfoFrame"]
    end

    local inf = CreateFrame("Frame", "CaniMasterInfoFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    inf:SetSize(460, 420)
    inf:SetPoint("CENTER")
    inf:SetMovable(true)
    inf:EnableMouse(true)
    inf:RegisterForDrag("LeftButton")
    inf:SetScript("OnDragStart", inf.StartMoving)
    inf:SetScript("OnDragStop", inf.StopMovingOrSizing)
    inf:SetClampedToScreen(true)
    inf:SetFrameStrata("FULLSCREEN_DIALOG")
    inf:SetToplevel(true)
    inf:Hide()
    ns.ApplyRoundedBackdrop(inf, 0.97)

    local title = inf:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14)
    title:SetText("Что такое канимации?")
    title:SetTextColor(0.95, 0.72, 0.68)

    local accent = inf:CreateTexture(nil, "ARTWORK")
    accent:SetHeight(2)
    accent:SetPoint("TOPLEFT", 12, -32)
    accent:SetPoint("TOPRIGHT", -12, -32)
    accent:SetTexture("Interface\\Buttons\\WHITE8X8")
    accent:SetGradientAlpha("HORIZONTAL", 0.62, 0.34, 0.30, 0.05, 0.62, 0.34, 0.30, 0.95)

    ns.CreateStyledCloseButton(inf)

    local scroll = CreateFrame("ScrollFrame", "CaniMasterInfoScroll", inf, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, -40)
    scroll:SetPoint("BOTTOMRIGHT", -24, 16)

    local child = CreateFrame("Frame", nil, scroll)
    child:SetWidth(396)

    local text = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", 2, -4)
    text:SetPoint("TOPRIGHT", -2, -4)
    text:SetJustifyH("LEFT")
    text:SetJustifyV("TOP")
    text:SetText(GUIDE)

    child:SetHeight(text:GetStringHeight() + 12)
    scroll:SetScrollChild(child)

    ns.RegisterScaledFrame(inf)

    return inf
end
