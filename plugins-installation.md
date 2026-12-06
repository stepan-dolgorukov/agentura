# Плагины для AI-агентов: код и научные статьи

Звёзды GitHub — приблизительно, декабрь 2026.

## Написание и анализ кода

| Инструмент | Тип | Зачем |
|---|---|---|
| [Serena](https://github.com/oraios/serena) (★~32k) | MCP | Символьная навигация и правки через LSP, 40+ языков, поиск ссылок, рефакторинг. Экономит контекст по сравнению с чтением файлов целиком. |
| [Context7](https://github.com/upstash/context7) (★~66k) | MCP | Актуальная документация библиотек под конкретную версию. Убирает главный источник галлюцинаций — устаревшие API. |
| [ast-grep](https://github.com/ast-grep/ast-grep) (★~17k) | CLI/MCP | Структурный поиск и переписывание по AST (tree-sitter). Лучшее для массовых механических правок в большом репозитории. |
| [Semgrep MCP](https://github.com/semgrep/mcp) (+ плагин Guardian) | MCP/plugin | SAST прямо в цикле агента: сканирование записываемых файлов, разбор находок, генерация фиксов. Vendor-backed. |
| DeepWiki MCP | MCP | Бесплатный Q&A по публичным репозиториям, без авторизации. Быстрый вход в незнакомый проект. |
| [mcp-language-server](https://github.com/isaacphi/mcp-language-server) (★~1.6k) | MCP | Обёртка «любой LSP → MCP», если нужного языка нет в Serena. |
| Anthropic code-review | plugin | Параллельные ревьюеры с confidence-scoring, отсев ложных срабатываний. Официальный, из `claude-plugins-official`. |
| [Ponytail](https://github.com/DietrichGebert/ponytail) | skill/plugin | Дисциплина «не писать лишнего»: меньше кода и стоимости без потери safety. Дополнение к Serena/Semgrep, не замена. |

Самый сильный «плагин» для кода — тулчейн языка, подключённый хуками: `ruff` + `pyright`, `tsc` + `eslint`, `clippy`, `clangd`/`clang-tidy`, `go vet`. Агент, который после каждой правки получает ошибки компилятора, работает надёжнее любого «умного» MCP.

**CodeQL** — семантически самый глубокий анализ, но тяжёлый и не для интерактивного цикла: правильнее гонять в CI и давать агенту читать SARIF.

## Научные статьи и исследовательская работа

| Инструмент | Тип | Зачем |
|---|---|---|
| [Zotero MCP](https://github.com/54yyyu/zotero-mcp) (★~6k) | MCP | Поиск по локальной библиотеке, цитаты, BibTeX, заметки. Нужен Zotero + Better BibTeX. |
| [arxiv-mcp-server](https://github.com/blazickjp/arxiv-mcp-server) (★~3.3k) | MCP | Поиск/скачивание статей, чтение секций из LaTeX-исходников, BibTeX из метаданных. |
| [doi-mcp](https://github.com/tfscharff/doi-mcp), официальный OpenAlex connector | MCP/API | Проверка DOI/цитат по Crossref, OpenAlex, Semantic Scholar, отлов retraction и галлюцинированных ссылок. API зрелые, MCP-обёртки молоды — бери те, что вызывают официальный API. |
| [typst-mcp](https://github.com/johannesbrandenburger/typst-mcp) (★~190), latex-mcp | MCP | Компиляция с структурированными ошибками, навигация по секциям. Для LaTeX честная альтернатива — shell + `latexmk`/`chktex`/`lacheck`. |
| [Vale](https://github.com/vale-cli/vale) + [vale-cli/agent-tools](https://github.com/vale-cli/agent-tools) (★~6.5k) | CLI/hook | Линтер прозы «как ESLint»: стиль, читаемость, клише, канцелярит. Понимает Markdown/TeX, не трогает код и формулы. |
| LanguageTool | API/hook | Грамматика и орфография, поддерживает русский; можно self-host ради приватности. |
| Anthropic skills: `docx`, `pdf`, `xlsx`, `doc-coauthoring` ([anthropics/skills](https://github.com/anthropics/skills), ★~200k) | Skills | Финальные артефакты: правки в Word с tracked changes, извлечение из PDF, таблицы. |
| [MarkItDown](https://github.com/microsoft/markitdown) (★~200k) | CLI | PDF/DOCX/PPTX → Markdown для загрузки в контекст. |
| [PaperQA2](https://github.com/future-house/paper-qa) (★~9.7k) | standalone | RAG по научным PDF с цитатами и высокой точностью. Не MCP, но оборачивается в него за вечер. |
| [STORM](https://github.com/stanford-oval/storm) (★~32k) | standalone | Генерация длинных обзоров с цитатами. Проект подзаброшен (последний push — 2025) — для продакшена осторожно. |

Коммерческие **Consensus, Elicit, Scite** дают хороший поиск литературы и местами MCP/коннекторы, но закрыты и платны: для черновика обзора — норм, для воспроизводимости — нет.

## Автоматическая установка

Общий манифест — [`plugins.nix`](./plugins.nix). Каждый агент импортирует его и при первом запуске сам ставит MCP-серверы, плагин `agentura-research` и скиллы. Повторные запуски ничего не переустанавливают: у Grok, Antigravity и Codex для этого есть stamp-файлы с хэшем конфигурации.

| Агент | Как ставится | Где хранится |
|---|---|---|
| Claude | флаги `--mcp-config` и `--plugin-dir` при каждом запуске, домашний конфиг не меняется | `~/.claude.json` не трогается |
| Grok | `grok mcp add` и `grok plugin install` | `~/.grok/config.toml`, `~/.grok/installed-plugins` |
| Antigravity | `agy mcp add` и `agy plugin install` | `~/.gemini/config/mcp_config.json`, `~/.gemini/config/plugins` |
| Codex | `codex mcp add`, marketplace и `codex plugin add` | `~/.codex/config.toml`, плагины в `~/.codex` |

Что именно устанавливается:

- **MCP:** Serena (контекст `claude-code`, `grok`, `codex` или `ide-assistant`), Semgrep MCP, Zotero (`ZOTERO_LOCAL=true`), arXiv, Context7, DeepWiki и OpenAlex.
- **Скиллы:** официальные Anthropic `docx`, `pdf`, `xlsx`, `doc-coauthoring` (зафиксированный коммит `anthropics/skills`) плюс собственные `agentura-research`, `agentura-prose`, `agentura-code`.
- **CLI:** `ast-grep`, `vale`, `typst`, `pandoc`, обёртки `agentura-semgrep` и `agentura-markitdown`.

Python-серверы (Serena, Zotero, arXiv, Semgrep, MarkItDown) запускаются через `uvx` с зафиксированными версиями. Пакеты скачиваются в `~/.cache/agentura/uv` при первом обращении, поэтому первый запуск требует сети; во всех обёртках выставлен `MCP_TIMEOUT=300000`, чтобы скачивание не обрывало подключение. Semgrep и MarkItDown намеренно не собираются из nixpkgs: `semgrep-core` падает на `patchelf` в закреплённом nixpkgs, а `markitdown` тянет слишком большой closure.

### Что не устанавливается автоматически

- **LanguageTool** — отдельный сервер, в том числе для русского; поднимается самостоятельно.
- **PaperQA2** и **STORM** — standalone-инструменты, а не MCP-серверы.
- **Consensus, Elicit, Scite** — закрытые коммерческие сервисы.
- **doi-mcp**, **typst-mcp**, **mcp-language-server** — нет поддерживаемой упаковки в nixpkgs/PyPI; при необходимости ставятся вручную.
- **Anthropic code-review** из `claude-plugins-official` и **Semgrep Guardian** — не входят в набор; установлен только Semgrep MCP.
- **CodeQL** — тяжёлый анализ для CI, а не для интерактивного цикла.

### Ограничения

- OpenAlex требует OAuth при первом обращении. Для Codex запись в `config.toml` создаётся без запуска входа в браузере; авторизация выполняется позже командой `codex mcp login agentura-openalex`.
- Zotero MCP работает с локальной библиотекой Zotero (нужен Better BibTeX); без запущенного Zotero сервер вернёт пустой результат.
- Установщики меняют только свои ключи `agentura-*` и не перезаписывают privacy-настройки агентов.
