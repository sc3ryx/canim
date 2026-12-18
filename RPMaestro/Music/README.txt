RP Maestro — папка для ваших музыкальных файлов
=================================================

1. Разложите файлы (.ogg или .mp3) по подпапкам категорий, например:

     Music\battle\my_epic_fight.mp3
     Music\dark\creepy_ruins.ogg
     Music\tavern\ale_song.mp3

2. Зарегистрируйте каждый файл в файле ..\CustomMusic.lua строкой вида:

     RPMaestro.RegisterTrack("battle", "my_epic_fight", "Моя боевая тема",
         "Interface\\AddOns\\RPMaestro\\Music\\battle\\my_epic_fight.mp3")

3. Раздайте всем игрокам этот же аддон с теми же файлами —
   музыку в WoW нельзя передать по сети, она играет локально у каждого.

Категории: battle, dark, scary, epic, tavern, sad, nature, mystery,
romance, city (+ «party», если раскомментирована в CustomMusic.lua).
