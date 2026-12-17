# Участие в разработке

<p align="right">
  <a href="./CONTRIBUTING.md">English</a> ·
  <a href="./CONTRIBUTING.ru.md"><b>Русский</b></a>
</p>

Этот репозиторий — **сообщественный форк** [open-pencil/open-pencil](https://github.com/open-pencil/open-pencil). Он следует за upstream и добавляет HarmonyOS ArkWeb HAP-оболочку (`harmony/`).

- **Работа только форка** (HarmonyOS, упаковка для MatePad Edge, документация форка): issues и pull request — **сюда**, в [Zabovsky/open-pencil](https://github.com/Zabovsky/open-pencil).
- **Исправления и возможности ядра редактора**, которые должны попасть в OpenPencil: лучше отправлять **в upstream**, чтобы ими пользовались все. Здесь их всё равно можно сначала обсудить.
- Вопросы по этому форку: [Discussions](https://github.com/Zabovsky/open-pencil/discussions) или [Issues](https://github.com/Zabovsky/open-pencil/issues).
- Сообщество upstream: [Discussions](https://github.com/open-pencil/open-pencil/discussions) и [Discord](https://discord.gg/4wXc9fuZfm).
- Безопасность: сообщайте приватно — см. [SECURITY.ru.md](./SECURITY.ru.md). Не открывайте публичный issue или PR про уязвимости.

## Где живут правила

- `CONTRIBUTING.ru.md` (этот файл): установка, PR, проверки, коммиты для **этого форка**.
- [`AGENTS.md`](./AGENTS.md): карта репозитория и сквозные соглашения; читайте guide на каждом пути, который меняете.
- [`harmony/AGENTS.md`](./harmony/AGENTS.md) и [`harmony/README.md`](./harmony/README.md): правила оболочки HarmonyOS и шаги сборки.
- Процесс upstream полезен как фон: [open-pencil CONTRIBUTING](https://github.com/open-pencil/open-pencil/blob/master/CONTRIBUTING.md), [`packages/docs/development/`](packages/docs/development/).

## Установка

```sh
git clone https://github.com/Zabovsky/open-pencil.git
cd open-pencil
bun install
bun run build:packages
bun run dev:portless  # веб-редактор: https://open-pencil.localhost
bun run dev           # фиксированный http://localhost:1420 для Playwright, Tauri и Dev Containers
bun run tauri dev     # desktop (нужен Rust)
```

Опциональный remote для синхронизации с upstream:

```sh
git remote add upstream https://github.com/open-pencil/open-pencil.git
git fetch upstream
```

Первый запуск Portless создаёт и доверяет локальный HTTPS-сертификат. Связанные worktree получают URL с префиксом ветки. Если маршрутизация или доверие к сертификату ломаются — `bunx portless doctor`.

Репозиторий также работает в любом инструменте с поддержкой [Dev Container](https://containers.dev/): контейнер фиксирует Bun, ставит зависимости и пробрасывает порт 1420; старт — `bun run dev`. Нативная разработка Tauri требует [Rust](https://rustup.rs/) и [предпосылки Tauri v2](https://v2.tauri.app/start/prerequisites/) на хосте.

### HarmonyOS

```sh
bun run harmony:pack          # packages + Vite, копирование dist/ в rawfile HAP
bun run harmony:check-layout  # проверка дерева оболочки; отказ при секретах подписи в git
bun run harmony:install-hints # чеклист sideload и smoke
```

Откройте `harmony/` в DevEco Studio, настройте подпись **только на своей машине** и никогда не коммитьте пути к сертификатам или пароли. Подробности: [harmony/README.md](./harmony/README.md).

## Как менять код

- Перед новым хелпером, типом, компонентом или тестовой утилитой посмотрите owning-папку и переиспользуйте уже принятые механизмы.
- Сохраняйте границы пакетов и публичные экспорты. Держите PR сфокусированными.
- Для пользовательских изменений, которые должны попасть в release notes, следуйте `changes/README.md` и `AGENTS.md` (Documentation and changelog).
- Тесты — по [архитектуре тестирования](packages/docs/development/testing.md) и `tests/AGENTS.md`.
- Фикстуры `.fig` в `tests/fixtures/` и шрифты в `tests/fixtures/fonts/` — Git LFS.

## Проверки качества

Перед PR в этот форк:

```sh
bun run check        # lint, типы, архитектура, docs, пакеты, дубли, tooling
bun run format       # oxfmt со сортировкой импортов
bun run test:unit    # bun:test, engine/unit
bun run test         # Playwright E2E и визуальная регрессия
```

Для изменений только упаковки HarmonyOS как минимум: `bun run harmony:check-layout` и один раз `bun run harmony:pack`, если менялись веб-приложение или оболочка.

## Pull request

PR должен читаться без угадывания замысла автора.

### Заголовок PR

- Пишите заголовок на английском (обсуждение по-русски в теле — нормально, если помогает).
- Будьте конкретны; избегайте размытых заголовков вроде `fix`, `update` или `WIP`.
- Используйте Conventional Commits, например `feat(harmony): pack Vite dist into HAP rawfile` или `docs: clarify fork security contacts`.

### Тело PR

- Сформулируйте проблему, зачем это важно и какой результат.
- Укажите, изменение **только для форка** или его планируется **отправить в upstream**.
- Перечислите реально выполненные команды (`bun run check`, точечные тесты, `harmony:pack`, …) и их результат.
- Если LLM существенно помог — назовите известные модели; иначе напишите `None`.
- Идентификаторы, пути и логи оставляйте в исходном виде.

### Ревью

- На каждый тред отвечайте коммитом с фиксом или ясной причиной несогласия.
- Предпочитайте существующие абстракции; ссылайтесь на правила репозитория или соседние аналоги.
- Для HarmonyOS подтвердите упаковку, sideload и отсутствие секретов подписи в коммите.

## Лицензирование

Вклад лицензируется так же, как файлы, которые он меняет, по карте [`REUSE.toml`](./REUSE.toml): MIT для большей части репозитория и Apache-2.0 для OpenPencil Cloud. См. [LICENSE](./LICENSE) и справочный перевод [LICENSE.ru.md](./LICENSE.ru.md).

## Коммиты

### Атрибуция

Вклады с помощью ИИ приветствуются. Людей указывайте в authorship и `Co-authored-by`; не добавляйте ИИ-ассистентов как соавторов. Раскрытие помощи ИИ — в PR.

### Сообщения коммитов

Формат: `type(optional-scope): short description`, например `fix(harmony): restore empty signingConfigs`.

Допустимые типы: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, `chore`. Тема — короткая, в императиве, без точки в конце. Имена продуктов сохраняют регистр (HarmonyOS, MCP, CLI, `.fig`, …).

```sh
bun run check:commits --last
bun run check:commits --from origin/master --to HEAD --verbose
```
