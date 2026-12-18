-- CustomMusic.lua
-- Сюда добавляются ваши собственные треки (ogg или mp3).
--
-- 1. Положите файл в папку:
--      Interface\AddOns\RPMaestro\Music\<Категория>\<Файл>
--    Категория — одна из: battle, dark, scary, epic, tavern, sad,
--    nature, mystery, romance, city (или своя — тогда добавьте её через AddCategory).
--
-- 2. Зарегистрируйте трек строкой ниже (раскомментируйте и отредактируйте):
--      RPMaestro.RegisterTrack("battle", "my_epic_fight", "Моя боевая тема", "Interface\\AddOns\\RPMaestro\\Music\\battle\\my_epic_fight.mp3")
--
-- Формат: RegisterTrack(категория, короткий_идентификатор, название_в_списке, путь_к_файлу)
-- Путь указывается от корня игры, разделители — двойные обратные слэши.
-- Файлы раздавайте всем игрокам вместе с аддоном: музыку слышат только те,
-- у кого есть этот же файл.

RPMaestro.AddCategory("party", "Весёлая", "Interface\\Icons\\INV_Misc_Gift_03")
