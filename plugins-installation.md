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
