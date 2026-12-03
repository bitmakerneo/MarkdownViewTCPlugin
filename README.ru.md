# MarkdownView TC Plugin (`wlx` / `wlx64`)

[English](README.md) | [Русский](README.ru.md)

Быстрый и лёгкий нативный **LS-плагин (Lister) для Total Commander** (`MarkdownView.wlx` / `MarkdownView.wlx64`), предназначенный для просмотра документов Markdown (`.md`, `.markdown`) по клавише **`F3`** или в режиме быстрого просмотра (**`Ctrl+Q`**) без использования тяжёлых браузерных движков (WebView2, CEF и т.д.).

Построен на базе нативных VCL-компонентов [TMarkdownView](https://github.com/bitmakerneo/TMarkdownView) и [TRichView](https://github.com/bitmakerneo/TRichView).

![Быстрый просмотр в Total Commander](docs/preview.jpg)

## Возможности

* **Мгновенный запуск:** чистый нативный рендеринг на Pascal без запуска браузерных процессов — файлы `README.md` открываются за миллисекунды.
* **Полная поддержка Markdown и GFM:** заголовки (`#`–`######`), жирный шрифт, курсив, зачёркнутый текст, встроенный код, многострочные блоки кода, цитаты, вложенные списки, разделители, локальные изображения и таблицы GitHub Flavored Markdown (GFM) с выравниванием столбцов.
* **Умная навигация:** внешние ссылки (открываются в браузере), внутренние якорные ссылки (`#раздел`) для перехода к заголовкам и переключение между связанными локальными Markdown-файлами (например, `[English](README.md) | [Русский](README.ru.md)`).
* **Интеграция с Lister и контекстное меню:** поддержка `F3` (Lister), `Ctrl+Q` (быстрый просмотр), переключения файлов клавишами `N` / `P`, проброса `Esc` / `Tab`, копирования (`Ctrl+C`), нативной печати (`Ctrl+P` или меню *Файл → Печать* в Lister) и экспорта в HTML через контекстное меню.
* **Поддержка 32-бит и 64-бит:** выпускается в двух вариантах — `MarkdownView.wlx` (x86, сборка в Delphi 7 / Delphi 13) и `MarkdownView.wlx64` (x64, сборка в Delphi 13).

## Установка в Total Commander

### Автоматическая установка (рекомендуется)
1. Скачайте архив `MarkdownView_TC_Plugin.zip` (32-бит) или `MarkdownView64_TC_Plugin.zip` (64-бит) со страницы [Releases](https://github.com/bitmakerneo/MarkdownViewTCPlugin/releases).
2. Откройте скачанный `.zip`-архив прямо внутри **Total Commander** (нажмите `Enter` на файле архива).
3. Подтвердите автоматическую установку плагина (`pluginst.inf`).

### Ручная установка
1. Распакуйте файлы плагина в каталог плагинов Total Commander (например, `%COMMANDER_PATH%\Plugins\wlx\MarkdownView\`).
2. Откройте **Конфигурация → Настройка → Правка/Просмотр → Настройка программы просмотра → LS-плагины**.
3. Нажмите **Добавить** и укажите `MarkdownView.wlx` (или `MarkdownView.wlx64`).

## Структура проекта

```text
├── bin/          # Скрипт сборки (make.cmd) и готовые x86/x64 архивы релиза
├── dcu/          # Промежуточные скомпилированные модули
├── docs/         # Скриншоты для документации
├── src/          # Исходный код плагина (uWLXPlugin.pas, pluginst.inf)
├── LICENSE       # Лицензия MIT
├── MarkdownViewTCPlugin.dpr / .dproj
├── README.md     # Документация на английском языке
└── README.ru.md  # Документация на русском языке
```

## Сборка из исходников

1. Убедитесь, что пути к [TMarkdownView](https://github.com/bitmakerneo/TMarkdownView), [TRichView](https://github.com/bitmakerneo/TRichView) и [sgmVersions](https://github.com/bitmakerneo/sgmVersions) добавлены в **Search Path** вашей IDE.
2. Откройте `MarkdownViewTCPlugin.dpr` (Delphi 7) или `MarkdownViewTCPlugin.dproj` (Delphi 13) и выполните сборку под **Win32** (`.wlx`) и/или **Win64** (`.wlx64`).

## Лицензия

Распространяется под лицензией MIT. Подробности смотрите в файле `LICENSE`.
