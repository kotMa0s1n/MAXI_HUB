# MaxiUI 1.2

Одна библиотека на выбор и отдельный файл твоего проекта. Внутри библиотек нет загрузчика хаба, списка игр и сетевых запросов. Пока ты не вызовешь `CreateWindow`, на экране ничего не появится.

| Файл | Вид | Размер по умолчанию |
| --- | --- | --- |
| [MaxiUI.lua](MaxiUI.lua) | Мятный акцент, вкладки слева | 630 × 440 |
| [MaxiUI_Top.lua](MaxiUI_Top.lua) | Сиреневый акцент, вкладки сверху | 590 × 430 |
| [MaxiUI_Compact.lua](MaxiUI_Compact.lua) | Голубой акцент, плотные элементы и вкладки снизу | 438 × 345 |

Каждый из трёх файлов самодостаточен. [Starter.lua](Starter.lua) показывает минимум кода, [Example.lua](Example.lua) демонстрирует две вкладки, работающий счётчик и остальные элементы. В примерах только первая строка подключения зависит от расположения библиотеки.

## Профиль, звук и прозрачность в 1.2

Обнови библиотеку и открой [Example.lua](Example.lua). В **Settings** измени **UI volume**, нажми **Test notification** и подстрой **Background transparency**. Для проверки звука сворачивания и открытия дважды нажми правый Shift.

- **Профиль.** В Sidebar внизу под вкладками закреплены круглый портрет, DisplayName и @Name локального игрока. В Top и Compact профиль занимает строку под содержимым. Пока фото загружается, отображается первая буква имени. Нажми на карточку, чтобы прочитать длинный ник целиком. Чтобы убрать профиль, передай `Profile = false` или `User = {Anonymous = true}` при создании окна.
- **Прозрачность.** Начальное значение 0.16. Команда `window:SetTransparency(0.25)` установит 25%. Диапазон от 0 до 0.5. Нулевое значение делает фон непрозрачным. Игра видна через подложку и карточки. Текст, фото и кнопки сохраняют контраст. Фильтры камеры не меняются.
- **Звук.** Громкость меняется через `window:SetSoundVolume(0.22)` от 0 до 1. Для выключения передай `Sounds = false` при создании окна или вызови `window:SetSoundsEnabled(false)`. Вызов с true вернёт звук. Для одного тихого сообщения используй `window:Notify({Title="Saved", Content="Done", Sound=false})`. При серии уведомлений сигнал звучит не чаще раза в 0.35 секунды.

Пример со стандартными значениями, которые можно заменить своими.

```lua
local window = UI:CreateWindow({
    Title = "My Project",
    Profile = true,
    Transparency = 0.16,
    SoundVolume = 0.22,
    Sounds = {
        Open = 9120132783,
        Notify = 9119802009,
        Close = 17628141786,
    },
})
```

В таблице Sounds можно указать один изменённый параметр. Значение false вместо ID отключает конкретный сигнал. Например, `Sounds = {Close = false}` оставляет звуки открытия и сообщений. Для воспроизведения клиенту нужен доступ к выбранным аудио. В архив входят ссылки на ассеты, исходные записи остаются в Roblox.

| Событие | Roblox Creator Store | Автор |
| --- | --- | --- |
| Запуск и повторное открытие | [Classic Synth Switch Tones 34](https://create.roblox.com/store/asset/9120132783) | Pro Sound Effects |
| Уведомление | [Synth Chime Single Synth Tone 3](https://create.roblox.com/store/asset/9119802009) | Pro Sound Effects |
| Сворачивание и закрытие | [Xellen — Menu Click](https://create.roblox.com/store/asset/17628141786) | Xellen, @X3ll3n |

## Что изменилось в 1.1

Стрелки, галочки, крестик и кнопка сворачивания теперь собраны из линий. При открытии списка стрелка разворачивается, а выбранный вариант получает галочку. Такой же индикатор есть на выбранном образце цвета. Активную вкладку отмечает полоска, а поля ввода подсвечиваются при фокусе.

Попробуй параметры окна, вкладок и кнопок в Example.lua. Для проверки стрелки открой Settings → Quality, выбери High и раскрой список ещё раз. Параметр Animations = false отключает переходы и сохраняет индикацию выбора.

Если скрипт уже читает одну из этих библиотек из ветки maxi-ui, достаточно заново запустить скрипт с обновлённым файлом. Для локальной копии обнови содержимое ModuleScript.

## Подключение из GitHub

Если в твоей клиентской среде уже работают HttpGet и loadstring, используй ссылку на проверенную копию библиотеки. В первой строке можно заменить имя файла. Ветка maxi-ui обновляется отдельно от main.

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua"))()
local window = UI:CreateWindow({Title = "My Project", Id = "MyProject"})
local main = window:Tab({Title = "Main"})

main:Button({
    Title = "Hello",
    Callback = function()
        window:Notify({Title = "My Project", Content = "Hello!"})
    end,
})
```

Удалённая загрузка выполняет содержимое файла с GitHub. Для фиксированной версии замени в ссылке имя ветки на SHA проверенного коммита. Если используешь копию из другого репозитория, поменяй владельца, репозиторий и ветку в первой строке.

## Подключение в Roblox Studio

1. Создай ModuleScript в ReplicatedStorage и назови его MaxiUI.
2. Удали исходное содержимое модуля и вставь целиком один выбранный файл библиотеки.
3. Создай LocalScript в StarterPlayer → StarterPlayerScripts и вставь Starter.lua или Example.lua.
4. Замени строку с loadstring на строку ниже. Нажми Play.

```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MaxiUI"))
```

При смене дизайна достаточно заменить содержимое ModuleScript. Можно также указать `Layout = "Sidebar"`, `"Top"` или `"Compact"` прямо в параметрах окна. Все три файла используют одинаковые методы.

## Переход с WindUI

Если скрипт использует переменную WindUI, сохрани её имя при подключении. Например, в Studio подойдёт такой код.

```lua
local WindUI = require(game:GetService("ReplicatedStorage"):WaitForChild("MaxiUI"))
local window = WindUI:CreateWindow({Title = "Settings", Id = "ProjectSettings"})
local tab = window:Tab({Title = "General"})
tab:Toggle({Title = "Music", Value = true, Callback = function(v) print(v) end})
```

Это самостоятельная реализация части API. Проверь вызовы по списку ниже. Имена Lucide вроде "eye", конфиги WindUI, плагины, сложные секции и старые методы разметки MaxiHubUI.create не реализованы. Файлы старых библиотек в папках игр оставь на месте.

## Настройки окна

- `Title` и `Author` задают заголовок и подпись. Для нескольких окон используй разные `Id`. Повторное создание окна с тем же Id заменит его.
- `Mark = "M"` меняет букву логотипа. Для `Icon` у окна, вкладок и кнопок можно передать числовой ID картинки или адрес rbxassetid://.
- `Accent = Color3.fromRGB(100, 220, 180)` задаёт акцент при создании окна.
- `Secondary = Color3.fromRGB(120, 166, 255)` задаёт второй цвет градиента на логотипе, разделителе и шкале. Если пропустить параметр, библиотека подберёт цвет автоматически.
- Встроенные имена для `Icon` у вкладок, кнопок и окна — `home`, `settings`, `sliders-horizontal`, `chart`, `layers`, `sparkle`, `plus`, `check`, `arrow`, `minus`, `close`, `down`. Чтобы скрыть значок вкладки, передай `Icon = false`.
- `Size = UDim2.fromOffset(600, 400)` задаёт исходный размер. `SideBarWidth` меняет ширину левого меню. На узком экране боковые вкладки перемещаются вверх. Слишком большое окно уменьшается до границ экрана.
- `Animations = false` отключает плавные переходы.
- `ToggleKey = Enum.KeyCode.RightShift` задаёт горячую клавишу. По умолчанию это правый Shift. Перетаскивай окно за заголовок. Минус скрывает его, крестик уничтожает.
- `OpenButton = {Title = "Menu", Enabled = true, OnlyMobile = false}` настраивает кнопку возврата.
- `window:Open()`, `window:Close()`, `window:Toggle()`, `window:SetTitle(text)`, `window:SelectTab(1)`, `tab:Select()`, `window:Destroy()` управляют окном. Первый раздел выбирается автоматически.
- `window:OnDestroy(function() ... end)` позволяет отключать обработчики собственного скрипта. Внутренние обработчики библиотека отключает сама.
- `window:Notify({Title = "Saved", Content = "Done", Duration = 3})` показывает одно уведомление. `UI:Notify(...)` использует последнее созданное окно.

## Элементы

В каждом интерактивном элементе укажи `Title`, при необходимости `Desc` и `Callback`. Примеры всех параметров есть в Example.lua.

| Вызов | Дополнительные параметры | Что получит Callback |
| --- | --- | --- |
| tab:Section("General") | Заголовок группы | Нет |
| tab:Paragraph({...}) | Desc | Нет |
| tab:Button({...}) | Без дополнительных параметров | Без аргументов |
| tab:Toggle({...}) | Value или Default | true или false |
| tab:Slider({...}) | Value = {Min = 0, Max = 100, Default = 25}, Step = 5, Suffix = "%" | Число |
| tab:Dropdown({...}) | Values = {"A", "B"}, Value = "A" | Один выбранный вариант |
| tab:Input({...}) | Placeholder, Value | Текст при потере фокуса |
| tab:Colorpicker({...}) | Default = Color3.fromRGB(255, 0, 0) | Color3 из палитры или поля #RRGGBB |

Сохрани результат создания элемента в переменную. Для элементов со значениями доступны `control:Get()`, `control:Set(value)` и `control:Set(value, false)`. Последний вызов меняет значение без запуска Callback. При создании Callback не вызывается. Для карточек есть `Lock()`, `Unlock()`, `SetTitle(text)`, `SetVisible(bool)` и `Destroy()`. Section возвращает текущую вкладку. Сохранение значений между сеансами остаётся в коде проекта.
