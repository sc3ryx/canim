local ns = CaniMaster

function ns.CreateInfoFrame()
    if _G["CaniMasterInfoFrame"] then
        return _G["CaniMasterInfoFrame"]
    end

    local inf = CreateFrame("Frame", "CaniMasterInfoFrame", UIParent, "BasicFrameTemplateWithInset")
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
    inf.TitleText:SetText("Что такое канимации?")

    local scroll = CreateFrame("ScrollFrame", "CaniMasterInfoScroll", inf, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -32)
    scroll:SetPoint("BOTTOMRIGHT", -30, 40)

    local html = CreateFrame("SimpleHTML", "CaniMasterInfoHtml", scroll)
    html:SetWidth(396)
    html:SetFontObject("p", GameFontNormal)
    html:SetFontObject("h1", GameFontNormalLarge)
    html:SetFontObject("h2", GameFontNormal)
    html:SetSpacing("p", 4)
    html:SetHyperlinksEnabled(true)
    html:SetScript("OnHyperlinkEnter", function(self, link)
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:SetText(link, 1, 1, 0.4)
        GameTooltip:Show()
    end)
    html:SetScript("OnHyperlinkLeave", function()
        GameTooltip:Hide()
    end)
    scroll:SetScrollChild(html)

    html:SetText([[<html>
<body>
<h1 align="center">CaniMaster v2.0</h1>
<br/>
<p>Полная переработка аддона <font color="#ffd100">CaniMaker 2000</font>. Спасибо прошлому разработчику за идею и первую базу канимаций, и большое спасибо игроку <font color="#ffd100">Eringar</font> — именно он анлокнул эти анимационные сегменты, которые проигрываются командой <font color="#88ccff">.cani t [id]</font>.</p>
<br/>
<p>Доработал и переписал аддон: <font color="#ffd100">sc3ry</font> — новый интерфейс, категории по расам, поиск, избранное и экспорт профиля.</p>
<br/>
<p>Простыми словами: это кусочки анимаций, из которых состоят привычные эмоуты вроде /wave. На персонаже в моменте может лежать только одна такая анимация-сегмент.</p>
<br/>
<p>Многие из них кривые или смешные, но часть позволяет вывести позинг на новые высоты: активные позы с руками на поясе, уникальные опирания, удобные «возлежания» и так далее.</p>
<br/>
<p>Некоторые анимации конечные: короткий удар идёт 2 секунды, второй клик его снимает, третий запускает заново.</p>
<br/>
<h1 align="center">Как играть анимацию</h1>
<br/>
<p>Выберите расу и подкатегорию слева, найдите анимацию в списке и нажмите <font color="#ffd100">ЛКМ</font>. Повторный клик по той же анимации снимает её. <font color="#ffd100">ПКМ</font> открывает меню: избранное, переименование, копирование команды.</p>
<br/>
<p>Быстрый способ: <font color="#88ccff">/cani 349</font> — проиграть анимацию по ID прямо из чата.</p>
<br/>
<h1 align="center">Как искать новые канишшки самому</h1>
<br/>
<p>Один и тот же ID на разных расах выглядит по-разному: что для человека «присесть», для эльфа может оказаться «обнять» или не сработать вовсе.</p>
<br/>
<p>1) Скачайте аддон Narcissus (для Shadowlands) и найдите эмоут, который хотите разобрать. Запомните его ID анимации (например, «SHY» — 83).</p>
<br/>
<p>2) Откройте на сайте wago.tools таблицу AnimKitSegment (клиент 10.2.7.55664) и поставьте фильтр AnimID = ваш ID.</p>
<br/>
<p>3) В столбце <font color="#ffd100">ParentAnimKitID</font> будут все сегменты-кандидаты для этого эмоута — их уже немного, можно перебирать руками через .cani t.</p>
<br/>
<p>4) Понравившиеся сохраняйте: кнопка «+» в главном окне добавит канимацию в вашу библиотеку.</p>
<br/>
<h2 align="center">Приятного позинга!</h2>
</body>
</html>]])

    return inf
end
