<p align="center">
  <img src="https://openpencil.dev/brand/app-icon.svg" width="72" height="72" alt="">
</p>

<h1 align="center">OpenPencil</h1>

<p align="center">
  <a href="./README.md">English</a> ·
  <a href="./README.ru.md"><b>Русский</b></a>
</p>

<p align="center">
  Сообщественный форк <a href="https://github.com/open-pencil/open-pencil">open-pencil/open-pencil</a>.<br>
  Открытый редактор дизайна для <code>.fig</code>, <code>.pen</code> и <code>.sketch</code>, со встроенным ИИ,<br>
  программируемым инструментарием и <b>HarmonyOS</b> ArkWeb HAP-оболочкой для MatePad Edge.
</p>

<p align="center">
  <a href="https://cloud.openpencil.dev/demo"><b>Попробовать upstream онлайн →</b></a> ·
  <a href="https://github.com/Zabovsky/open-pencil/releases">Релизы форка</a> ·
  <a href="https://openpencil.dev">Документация</a> ·
  <a href="./harmony/README.md">HarmonyOS</a> ·
  <a href="https://openpencil.dev/llms.txt">llms.txt</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="Лицензия MIT"></a>
  <a href="https://github.com/Zabovsky/open-pencil"><img src="https://img.shields.io/badge/fork-Zabovsky%2Fopen--pencil-24292f?logo=github" alt="Этот форк"></a>
  <a href="https://github.com/open-pencil/open-pencil"><img src="https://img.shields.io/badge/upstream-open--pencil%2Fopen--pencil-6e7781?logo=github" alt="Upstream"></a>
  <a href="./harmony/README.md"><img src="https://img.shields.io/badge/HarmonyOS-MatePad%20Edge-red" alt="HarmonyOS"></a>
</p>

> **Об этом форке.** Upstream OpenPencil развивается в [open-pencil/open-pencil](https://github.com/open-pencil/open-pencil). Этот репозиторий следует за ним и добавляет HarmonyOS (ArkWeb) HAP-оболочку для планшетов / 2in1, в том числе MatePad Edge. Продуктовая документация, хостинг Cloud и большинство релизов остаются у upstream, если здесь не указано иное.

![OpenPencil](packages/docs/public/screenshot.png)

## Установка

**macOS (Homebrew)** — cask upstream:

```sh
brew install --cask openpencil
```

Или скачайте с [релизов upstream](https://github.com/open-pencil/open-pencil/releases/latest), с [релизов этого форка](https://github.com/Zabovsky/open-pencil/releases) или откройте [веб-приложение](https://cloud.openpencil.dev) — установка не нужна.

Нужны macOS 13+ с актуальным Safari, Windows 10+ или Linux с WebKitGTK 2.40+; для веб-приложения — Chrome 111, Edge 111, Firefox 128 или Safari 16.4+. См. [системные требования](https://openpencil.dev/getting-started#system-requirements).

Для **HarmonyOS** (MatePad Edge / планшет / 2in1) соберите и установите HAP — см. [harmony/README.md](./harmony/README.md).

Официальные сборки upstream могут раз в день отправлять анонимный ping и делиться статистикой только с вашего согласия. Подробности — на [странице приватности](https://openpencil.dev/overview/privacy). Самостоятельные сборки и локальные сборки этого форка по умолчанию эту телеметрию не включают.

## Что добавляет этот форк

- **HarmonyOS ArkWeb HAP** — упаковывает веб-сборку OpenPencil в устанавливаемый HAP для MatePad Edge (планшет / 2in1, режим ПК). Это не порт Tauri на OpenHarmony; редактор остаётся Vite browser-приложением. Подробности: [harmony/README.md](./harmony/README.md).

Всё ниже наследуется от upstream OpenPencil, если форк не описывает иное.

## Возможности

- **Открывает `.fig`, `.pen` и `.sketch`** — чтение и запись нативных файлов Figma, открытие pen.dev и Sketch, копирование узлов между приложениями
- **ИИ собирает макеты** — опишите задачу в чате; свой ключ для крупных провайдеров или совместимого endpoint
- **Полностью программируемый** — headless CLI, XPath, Figma Plugin API и `openpencil` через `eval`, MCP-сервер для агентов, интеграции desktop-агентов
- **Линт, конвертация и токены** — инспекция документов, линт именования/layout/a11y, конвертация форматов, анализ цвета/типографики/отступов
- **Компоненты и варианты** — переиспользуемые компоненты, наборы, инстансы, переключение вариантов
- **Рабочие контролы** — поведения Reka UI (switch, slider, tabs, text field, …) с живым превью на холсте
- **Векторизация изображений** — слои-изображения в редактируемые векторы (Recraft / fal.ai)
- **Экспорт design → code** — JSX/Tailwind, токены, компонентные workflow
- **Vue SDK для своих редакторов** — headless-компоненты и composables. [Документация SDK →](https://openpencil.dev/programmable/sdk/)
- **Совместная работа в реальном времени** — P2P WebRTC-комнаты или документы Cloud
- **Опциональный Cloud** — свой [OpenPencil Cloud](https://openpencil.dev/cloud/) или [хостинг](https://cloud.openpencil.dev)
- **Auto layout и CSS Grid** — flex и grid через Taffy WASM
- **~20 МБ desktop-установщики** — Tauri v2 для macOS, Windows, Linux; также PWA в браузере

## CLI

```sh
npm install -g @open-pencil/cli
# или: bun add -g @open-pencil/cli
```

### Инспекция файлов

```sh
openpencil tree design.fig
openpencil find design.pen --type TEXT
openpencil node design.fig --id 1:23
openpencil info design.fig
```

### Запросы XPath

```sh
openpencil query design.fig "//FRAME[@width < 300]"
openpencil query design.fig "//SECTION//TEXT"
```

### Экспорт, конвертация и импорт

```sh
openpencil export design.fig                  # PNG
openpencil export design.fig -f jpg -s 2      # JPG ×2
openpencil export design.fig -f tailwind-jsx  # Tailwind JSX
openpencil convert design.pen design.fig
openpencil import card.html --css card.css
```

### Линт и анализ

```sh
openpencil lint design.fig --preset strict
openpencil analyze colors design.fig
openpencil variables design.fig
```

У каждой команды есть `--json`. См. [справочник CLI](https://openpencil.dev/reference/cli).

## ИИ и MCP

<kbd>⌘</kbd><kbd>J</kbd> (<kbd>Ctrl</kbd><kbd>J</kbd> на Windows и Linux) открывает встроенного ассистента (BYOK). Desktop coding agents и MCP описаны у upstream: [Coding agents](https://openpencil.dev/programmable/coding-agents), [MCP server](https://openpencil.dev/developers/mcp-server).

```sh
npm install -g @open-pencil/mcp
claude mcp add --scope user open-pencil -- openpencil-mcp
```

## HarmonyOS (этот форк)

```sh
bun install
bun run harmony:pack          # веб-сборка → rawfile HAP
bun run harmony:install-hints # чеклист sideload / smoke
```

Откройте папку `harmony/` в DevEco Studio, подпишите локально и запустите на устройстве. Полное руководство: [harmony/README.md](./harmony/README.md).

## Зачем

Figma — закрытая платформа со слабым программным доступом. OpenPencil — открытая альтернатива: MIT, local-first, нативное чтение `.fig`, всё скриптуется.

Этот форк сохраняет ту же идею и расширяет доставку на планшеты HarmonyOS.

## Сообщество

| | Upstream | Этот форк |
| --- | --- | --- |
| Чат | [Discord](https://discord.gg/4wXc9fuZfm) | — |
| Идеи / Q&A | [Discussions](https://github.com/open-pencil/open-pencil/discussions) | [Discussions](https://github.com/Zabovsky/open-pencil/discussions) |
| Баги | [Issues](https://github.com/open-pencil/open-pencil/issues) | [Issues](https://github.com/Zabovsky/open-pencil/issues) |
| Безопасность | [Private advisory](https://github.com/open-pencil/open-pencil/security/advisories/new) | [Private advisory](https://github.com/Zabovsky/open-pencil/security/advisories/new) |

Баги ядра редактора, не связанные с форком, лучше слать в upstream. Сюда — HarmonyOS, упаковка для MatePad Edge и прочая работа только этого форка.

Upstream финансируется независимо: [Поддержать OpenPencil на Ko-fi →](https://ko-fi.com/dannote)

## Участие в разработке

```sh
bun install
bun run dev:portless   # веб-редактор: https://open-pencil.localhost
bun run tauri dev      # desktop (нужен Rust)
bun run harmony:pack   # ассеты HarmonyOS HAP
```

- English: [CONTRIBUTING.md](CONTRIBUTING.md)
- Русский: [CONTRIBUTING.ru.md](CONTRIBUTING.ru.md)

Карта репозитория — в [AGENTS.md](AGENTS.md). Для desktop нужны [Rust](https://rustup.rs/) и [предпосылки Tauri v2](https://v2.tauri.app/start/prerequisites/).

### Стек

| Слой          | Технологии                                                      |
| ------------- | --------------------------------------------------------------- |
| Рендеринг     | Skia (CanvasKit WASM)                                           |
| Layout        | [Taffy](https://github.com/DioxusLabs/taffy) WASM (flex + grid) |
| UI            | Vue 3, Reka UI, Tailwind CSS 4                                  |
| Формат файлов | Kiwi binary + Zstd + ZIP                                        |
| Коллаб        | Trystero (WebRTC P2P) + Yjs (CRDT)                              |
| Desktop       | Tauri v2                                                        |
| HarmonyOS     | ArkWeb HAP (`harmony/`)                                         |
| AI/MCP        | Vercel AI SDK (BYOK), MCP SDK, Hono                             |

## Благодарности

OpenPencil создан Danila Poyarkov и [участниками](https://github.com/open-pencil/open-pencil/graphs/contributors). Этот форк строится на их работе.

Спасибо всем, кто присылает код, переводы, отчёты об ошибках и отзывы — в upstream и здесь.

## Лицензия

OpenPencil распространяется под [MIT License](./LICENSE), за исключением OpenPencil Cloud — [Apache License 2.0](./LICENSES/Apache-2.0.txt). Точные пути — в [`REUSE.toml`](./REUSE.toml).

- English (юридически обязательный текст): [LICENSE](./LICENSE)
- Русский (справочный перевод): [LICENSE.ru.md](./LICENSE.ru.md)

Copyright (c) 2026 Danila Poyarkov and OpenPencil contributors.  
Copyright (c) 2026 contributors to this fork ([Zabovsky/open-pencil](https://github.com/Zabovsky/open-pencil)).

## Безопасность

- English: [SECURITY.md](SECURITY.md)
- Русский: [SECURITY.ru.md](SECURITY.ru.md)
