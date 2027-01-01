<p align="center"><a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3831321632"><img src=".github/img/portada.ru.jpg" alt="Co-op Fixes. Этот мод ставьте первым." width="100%"></a></p>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3831321632"><img src=".github/img/b-steam.ru.svg" alt="Скачать бесплатно в Steam"></a>
  <a href="https://steamcommunity.com/id/litoxperaloca/myworkshopfiles/?appid=108600"><img src=".github/img/b-todos.ru.svg" alt="Все моды LX"></a>
</p>

<div align="center">

[English](README.md) · [Español](README.es.md) · **Русский**

`Project Zomboid B42.21+` · `CC0` · [Что нового](CHANGELOG.md)

</div>

# LX Coop Fixes

Вылеты, подтормаживания и сломанное прицеливание, которые проявляются только когда два человека делят один экран.

<table>
  <tr>
    <td width="33%" valign="top">Убирает вылет из-за транспорта, который закрывал игру при поездках вдвоём.</td>
    <td width="33%" valign="top">Возвращает второму игроку прицел, луч прицеливания и контур удара.</td>
    <td width="33%" valign="top">Убирает рывки при открытой карте и рядом с манекенами.</td>
  </tr>
</table>

<h3><img src=".github/img/t-hace.ru.svg" alt="Что делает" width="100%"></h3>

### Без вылетов и рывков

- **Вылет транспорта во время езды.** `BaseVehicle.update()` обращается к пустому чанку, когда предыдущий выгружается — при разделённом экране это происходит постоянно, потому что два игрока одновременно подгружают и выгружают чанки. Игра закрывается или зависает. Исправление заново регистрирует транспорт в том чанке, где он сейчас находится, ровно так же, как игра сделала бы мгновением позже.
- **Подтормаживания при открытой карте или миникарте.** Туман неисследованных зон хранится в одной текстуре, покрывающей весь загруженный мир — 4096×4096 RGBA, 64 МБ, на мире с далёкими модовыми картами. Каждый раз, когда кто-то заходит в неисследованный блок, игра заново загружает все 64 МБ. При двух исследующих игроках это происходит каждые несколько секунд. Теперь отправляются только изменившиеся строки — несколько КБ вместо 64 МБ. Картинка та же, подвисаний нет.
- **Подтормаживания возле манекенов.** Игра хранит уже нарисованные участки карты и перерисовывает их при любом изменении, а когда идёшь между мебелью, это почти каждый шаг. Каждый раз она одевала все манекены участка заново: новые модели и повторная сборка всех текстур тела и одежды на видеокарте. Теперь манекен, который выглядит так же, просто рисуется. Кроме того, на разделённом экране задания на отрисовку манекенов и трупов ставились в очередь по разу на игрока, и их текстуры навсегда оставались в видеопамяти. Теперь они освобождаются.

### Второй игрок снова целится

- **Второй игрок не мог прицелиться.** Несколько процедур прицеливания переводят позицию прицела через камеру *глобального* текущего игрока, а не владельца оружия. Для второго игрока это означало, что луч наводки шёл от камеры первого и никогда не находил зомби: ни зелёного круга, ни захвата цели, ни шанса попадания. Теперь каждый игрок целится через свою камеру.
- **У игроков 2+ вообще не было прицела.** `CombatManager.update()` обновляет прицел только первого игрока, поэтому игроки со второго по четвёртого никогда не получали шанс попадания, цвета прицела и состояние «цель найдена», из-за которого прицел прилипает к зомби. Теперь получают.
- **Контур целей ближнего боя для игроков 2-4.** Игра выделяет зомби, по которым придётся удар, только для первого игрока. Теперь такой же контур видят и остальные, каждый на своей половине. Заменяет Coop Melee Outline.

### Меню, журнал и другие моды

- **Меню и диалоги заезжали на половину другого игрока.** Контекстные меню вообще не знали о разделённом экране. В ISContextMenu.lua нет ни одной ссылки на область игрока на все 1237 строк: он измеряет и обрезает всё относительно всего окна, поэтому длинное меню переливалось на половину другого игрока, а подменю складывалось влево только у ПРАВОГО КРАЯ окна, чего у первого игрока не бывает никогда. Теперь меню измеряются, складываются и обрезаются по половине того, кто их открыл, и сильнее всего это било по нашему же LX Split-Screen Quick Build, который создаёт самые длинные меню набора. У длинных диалогов с прокруткой была та же беда: B42.21 уже центрирует ISModalDialog и ISTextBox правильно, там ничего не трогается, но ISModalRichText каждый кадр пересчитывается относительно всего окна и прижимается к его верхнему краю, поэтому диалог второго игрока уезжал на экран первого, едва начав расти.
- **Другие моды видят первого игрока.** После обновления всех игра оставляла текущим последнего игрока, и моды для одного игрока работали не с тем. Теперь первый игрок возвращается на место.
- **Инвентарь и Lifestyle.** Первое нажатие крестовины в инвентаре больше не теряется, а контекстное меню Lifestyle не ломается у второго игрока.
- **Потерянный опыт взлома замков.** Мод Lock Picking Skill запрашивает у игры множитель песочницы, которого для модовых навыков не существует, из-за чего происходит ошибка и опыт теряется. Теперь опыт начисляется в любом случае.
- **Поток ошибок в логе.** `IsoTree.isPlayerInsideARoom` выбрасывает исключение каждый кадр в некоторых домах, `LungeState` падает, когда зомби стоит ровно на своей цели, а строительство с геймпада запрашивает текстуру с именем `null`. Все три случая устранены в источнике.

<h3><img src=".github/img/t-instalar.ru.svg" alt="Установка" width="100%"></h3>

**Требует:** [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853).<br>
**По желанию:** [Lock Picking Skill (B42)](https://steamcommunity.com/sharedfiles/filedetails/?id=3774467540).

1. **Подпишитесь** на [LX Coop Fixes](https://steamcommunity.com/sharedfiles/filedetails/?id=3831321632) и [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853) в Steam, он скачает их сам.
2. **LX ставьте ниже.** В разделе **Mods** главного меню включите все, этот после ZombieBuddy. В `mod.info` это уже указано. Достаточно включить один раз для всех игроков. У сохранений свой список модов: измените его и там.
3. **Разрешите загрузку в ZombieBuddy.** В первый раз он спросит, можно ли загрузить Java-часть этого мода. Это нормально: пока вы не разрешите, ничего не загрузится.

<details>
<summary><b>Установка вручную</b></summary>

1. Скачайте [ZIP](https://github.com/litoxperaloca/LX_CoopFixes/archive/refs/heads/main.zip) и распакуйте его.
2. Переименуйте папку `LX_CoopFixes-main` в `LX_CoopFixes` и скопируйте её в папку модов:
   - Windows: `C:\Users\<вы>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Должно получиться `...\Zomboid\mods\LX_CoopFixes\42\mod.info`. Запустите игру, откройте **Mods** и включите мод.

</details>

<h3><img src=".github/img/t-opciones.ru.svg" alt="Настройки" width="100%"></h3>

Настройки → МОДЫ → **LX Coop Fixes**. Отдельный переключатель для каждого исправления, все включены.

### Примечания

- Каждый патч защищён: при любом неожиданном состоянии он отходит в сторону и игра работает точно как обычно. Ничто здесь не меняет баланс или геймплей.
- Оптимизация тумана карты отключается сама после повторяющихся ошибок и возвращается к штатной полной загрузке.
- Исправление манекенов хранит до 32 одетых манекенов и отключается само при первой ошибке.
- Требуется ZombieBuddy 2.3.0+ для загрузки Java-патчей. Отдельные class-файлы не устанавливаются.

<a name="mods"></a>

<h3><img src=".github/img/t-suite.ru.svg" alt="Ещё моды для двоих" width="100%"></h3>

**Моды спрашивают, кто «игрок». Всегда отвечает первый.** Разделённый экран — режим с наибольшим числом ошибок в стабильной B42, а лучшие моды рассчитаны на одного игрока или на онлайн. С геймпадом ещё хуже: новое прицеливание не даёт даже выстрелить в лежащего зомби. Моды LX закрывают этот разрыв. Каждый работает отдельно: ставьте только то, что нужно.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Снова попадайте по тому, кто ползёт у ваших ног." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Бандиты наконец знают, что вас двое." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Вошли вдвоём. Вышли вдвоём." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Такси посреди апокалипсиса." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/m-juan-de-los-muertos.jpg" alt="Juan de los Muertos. Убиваем ваших близких. Чем могу помочь?" width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. NPC видят вас обоих. И действуют соответственно." width="15%"></a>
<img src=".github/img/m-coop-fixes-aca.jpg" alt="Co-op Fixes. Этот мод ставьте первым." width="15%">
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. Второй игрок тоже летает." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. Один ведёт. Другой стреляет с крыши." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/m-companion-command.jpg" alt="Companion Command. По отряду на каждого." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING"><img src=".github/img/m-quick-build.jpg" alt="Quick Build. Стройте без гигантского окна." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE"><img src=".github/img/m-starter-kit.jpg" alt="Starter Kit. Дробовик, мачете и рюкзак с первой минуты." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE"><img src=".github/img/m-skills-boost.jpg" alt="Skills Boost. Начните с боя, а не с прокачки." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit"><img src=".github/img/m-nextgen-npc.jpg" alt="NextGen NPC Split. Эми готовит на вас обоих." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC"><img src=".github/img/m-living-npc.jpg" alt="Living NPC Split. Две семьи. Один экран." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend"><img src=".github/img/m-revive-friend.jpg" alt="Revive Friend Split. Одна кнопка, чтобы поднять друга." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo"><img src=".github/img/m-yo-te-llevo.jpg" alt="Yo Te Llevo Split. Рана в ноге? Забирайся на плечо." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL"><img src=".github/img/m-last-hospital.jpg" alt="Last Hospital Split. Одна история на двоих." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me"><img src=".github/img/m-stay-with-me.jpg" alt="Stay With Me Split. Она остаётся с вами обоими." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod"><img src=".github/img/m-girlfriend.jpg" alt="Girlfriend Mod Split. Каждому своя пара." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TheodoreSplit"><img src=".github/img/m-theodore.jpg" alt="Theodore Split. Ваш сын наконец видит вас обоих." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NPCBasesSplit"><img src=".github/img/m-npc-bases.jpg" alt="NPC Bases Split. Карта заселяется, пока вы путешествуете." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HydeCoSplit"><img src=".github/img/m-underground.jpg" alt="Knox Underground Split. Спускайтесь вдвоём. У каждого своя маска." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER"><img src=".github/img/m-texture-optimizer.jpg" alt="Texture Optimizer. Появилась машина, а экран не замер." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_GunworksSplit"><img src=".github/img/m-gunworks.jpg" alt="Gunworks Split. Граната падает туда, куда вы целитесь." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_LifestyleSplit"><img src=".github/img/m-lifestyle.jpg" alt="Lifestyle Split. Танцуйте вместе. Мир уже кончился." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_RasBodySplit"><img src=".github/img/m-ras-body.jpg" alt="ra’s Body Split. Второй игрок вернётся таким, каким вы его оставили." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp"><img src=".github/img/m-bandits-vehicles.jpg" alt="Bandits Vehicles Split. Они едут на машинах. И теперь за вами обоими." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs"><img src=".github/img/m-low-pc.jpg" alt="Better Performance. Пусть гора трупов не тормозит игру." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE"><img src=".github/img/m-split-performance.jpg" alt="Split-Screen Performance. Игра рисует всё дважды. Мод распределяет эту работу." width="15%"></a>
</p>

<details>
<summary><b>Что делает каждый</b></summary>

- [LX Split Aim](https://github.com/litoxperaloca/LX_SplitAim). Снова попадайте по тому, кто ползёт у ваших ног.
- [LX Bandits Split-Screen Fix](https://github.com/litoxperaloca/LX_BanditsSplit). Бандиты наконец знают, что вас двое.
- [LX Extraction Mode Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad). Вошли вдвоём. Вышли вдвоём.
- [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver). Такси посреди апокалипсиса.
- [LX Juan de los Muertos](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS). Убиваем ваших близких. Чем могу помочь?
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). NPC видят вас обоих. И действуют соответственно.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). Второй игрок тоже летает.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). Один ведёт. Другой стреляет с крыши.
- [LX Companion Command Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand). По отряду на каждого.
- [LX Split-Screen Quick Build](https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING). Стройте без гигантского окна.
- [LX Split-Screen Welcome Package](https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE). Дробовик, мачете и рюкзак с первой минуты.
- [LX Split-Screen Skills Boost](https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE). Начните с боя, а не с прокачки.
- [LX NextGen NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_NextGenNPCSplit). Эми готовит на вас обоих.
- [LX Living NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC). Две семьи. Один экран.
- [LX Revive Friend Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend). Одна кнопка, чтобы поднять друга.
- [LX Yo Te Llevo Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo). Рана в ноге? Забирайся на плечо.
- [LX Last Hospital Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL). Одна история на двоих.
- [LX Stay With Me Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me). Она остаётся с вами обоими.
- [LX Girlfriend Mod Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod). Каждому своя пара.
- [LX Theodore Split-Screen Fix](https://github.com/litoxperaloca/LX_TheodoreSplit). Ваш сын наконец видит вас обоих.
- [LX NPC Bases Split-Screen Fix](https://github.com/litoxperaloca/LX_NPCBasesSplit). Карта заселяется, пока вы путешествуете.
- [LX HydeCo Underground Split-Screen Fix](https://github.com/litoxperaloca/LX_HydeCoSplit). Спускайтесь вдвоём. У каждого своя маска.
- [LX Split-Screen Texture Optimizer](https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER). Появилась машина, а экран не замер.
- [LX Gunworks Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_GunworksSplit). Граната падает туда, куда вы целитесь.
- [LX Lifestyle Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_LifestyleSplit). Танцуйте вместе. Мир уже кончился.
- [LX ra's Body Mod Split-Screen Fix](https://github.com/litoxperaloca/LX_RasBodySplit). Второй игрок вернётся таким, каким вы его оставили.
- [LX Bandits Vehicles Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp). Они едут на машинах. И теперь за вами обоими.
- [LX Better Performance on Low PCs](https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs). Пусть гора трупов не тормозит игру.
- [LX Split-Screen Performance](https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE). Игра рисует всё дважды. Мод распределяет эту работу.

</details>

Мод помог вашему коопу? [Палец вверх в Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3831321632) занимает десять секунд и помогает другим его найти. Нашли ошибку? [Напишите здесь](https://github.com/litoxperaloca/LX_CoopFixes/issues) и приложите конец файла `console.txt`.

Если эти моды починили ваш кооп, можете угостить меня кофе.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.ru.svg" alt="Угостить кофе"></a>

### Лицензия

**CC0 1.0 Universal**, общественное достояние. Делайте что угодно: копируйте, меняйте, добавляйте в сборки, публикуйте, продавайте. Разрешение и указание автора не нужны, но всегда приятны. См. [`LICENSE`](LICENSE).

<p align="center"><sub>Моды сделал <a href="https://github.com/litoxperaloca">litoxperaloca</a>, без связи с The Indie Stone. Project Zomboid принадлежит им, а каждый оригинальный мод — его автору.</sub></p>
