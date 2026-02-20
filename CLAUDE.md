# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

KitchenOwl is a self-hosted grocery list and recipe manager with a **Flask** (Python) backend and a **Flutter** (Dart) frontend targeting iOS, Android, Web, macOS, and Windows.

## Backend (Python/Flask)

**Location:** `backend/`
**Package manager:** [uv](https://github.com/astral-sh/uv) — use `uv run <cmd>` rather than activating venv manually.
**Python version:** 3.14+ (pinned in `.python-version`)

### Setup & Running
```bash
cd backend
uv sync
uv run pre-commit install
uv run flask db upgrade       # Apply database migrations
uv run wsgi.py                # Dev server on localhost:5000
```

### Testing & Quality
```bash
uv run pytest --cov=./ --cov-report=term   # Run tests with coverage
uv run ruff check .                         # Linting
uv run ruff format .                        # Formatting
uv run pyright                              # Type checking (strict mode)
uv run pre-commit run --all-files           # All pre-commit hooks (ruff check + format)
```

### Single test
```bash
uv run pytest tests/api/test_api_recipe.py
```

### Architecture
- **`app/controller/`** — Flask blueprints / API route handlers
- **`app/models/`** — SQLAlchemy ORM models
- **`app/service/`** — Business logic (ingredient parsing, recipe scraping, mail, etc.)
- **`app/sockets/`** — Flask-SocketIO real-time WebSocket handlers
- **`app/jobs/`** — Celery + APScheduler background tasks (suggestion clustering, etc.)
- **`app/helpers/`** — Shared decorators and mixins (e.g., `authorize_household`)
- **`app/errors/`** — Custom exception types
- **`wsgi.py`** — App factory entry point (Flask + SocketIO)
- **`app/config.py`** — All Flask config, DB/JWT/Celery setup

Database defaults to SQLite (`/data/database.db`); PostgreSQL is supported via `DB_*` environment variables. Migrations are managed by Flask-Migrate (`flask db upgrade` runs automatically in Docker via `entrypoint.sh`).

## Frontend (Flutter/Dart)

**Location:** `kitchenowl/`
**Dart SDK:** 3.0.0 – 4.0.0; Flutter 3.38.5+

### Setup & Running
```bash
cd kitchenowl
flutter pub get
flutter run -d chrome        # Web
flutter run                  # Connected device/emulator
```

### Testing & Quality
```bash
flutter analyze              # Dart analyzer
flutter test                 # Unit/widget tests
flutter test --machine > test-results.json   # Machine-readable (CI format)
```

### Build
```bash
flutter build apk            # Android
flutter build web            # Web
flutter build windows        # Windows
flutter build macos          # macOS
```

### Architecture
State management uses **Flutter BLoC / Cubit** pattern:
- **`lib/cubits/`** — All Cubits (30+); each feature area has its own Cubit
- **`lib/pages/`** — Route-level screens; registered in `lib/router.dart` (GoRouter)
- **`lib/services/api/`** — HTTP API client split by domain (household, recipe, shoppinglist, etc.) with a shared `ApiService` base
- **`lib/models/`** — Plain Dart model classes
- **`lib/widgets/`** — Reusable UI components
- **`lib/l10n/`** — ARB localization files (40+ languages); generated code lands in `lib/gen/l10n/`

## Key Environment Variables (Docker/Production)

| Variable | Purpose |
|---|---|
| `JWT_SECRET_KEY` | Must be set in production |
| `STORAGE_PATH` | Data persistence path |
| `DB_DRIVER / DB_HOST / DB_USER / DB_PASSWORD / DB_NAME` | PostgreSQL config |
| `OPEN_REGISTRATION` | Allow self-signup |
| `FRONT_URL` | CORS allowed origin |
| `BASE_HREF` | For non-root deployments |
| `COLLECT_METRICS` | Enable Prometheus metrics |

## Docker Compose Variants

- `docker-compose.yml` — Standard single-node (nginx + backend, SQLite)
- `docker-compose-postgres.yml` — PostgreSQL backend
- `docker-compose-rabbitmq.yml` — Adds RabbitMQ for Celery
- `docker-compose-single.yml` — All-in-one single container

## CI/CD (GitHub Actions)

- **`pytest.yml`** — Triggered on push/PR to `backend/**`; runs pytest with coverage
- **`tests.yaml`** — Triggered on push/PR to `kitchenowl/**`; runs `flutter analyze` + `flutter test`
- Release tags trigger automated Docker Hub, Play Store, App Store, and docs deployments

## Stock Management Feature (custom fork)

This fork adds household stock management on top of the upstream codebase.
Development plan and PRDs are in `.plan/` at the repo root.

### Quick overview
- New model: `StockItem` (`backend/app/models/stock.py`)
- New API: `/api/household/{id}/stock` (CRUD) + `/api/recipe/{id}/stock-status`
- New Flutter: `StockCubit`, `StockPage`, `ViewsEnum.stock`, recipe in-stock indicators

### Key files added by this fork
| File | Purpose |
|---|---|
| `backend/app/models/stock.py` | StockItem SQLAlchemy model |
| `backend/app/controller/stock/` | Stock CRUD API controller |
| `backend/migrations/versions/f3a7e1d29c84_add_stock_item.py` | DB migration |
| `kitchenowl/lib/models/stock_item.dart` | Dart StockItem model |
| `kitchenowl/lib/services/api/stock.dart` | Stock API service extension |
| `kitchenowl/lib/cubits/stock_cubit.dart` | Stock state management |
| `kitchenowl/lib/pages/household_page/stock.dart` | Pantry UI page |

### Merge strategy when pulling upstream
1. Migration: update `down_revision` to merge head if upstream added migrations
2. `views_enum.dart`: re-insert `stock` at correct index position after upstream changes
3. `household_page.dart`: re-add StockCubit init/dispose/provide after upstream changes
4. `recipe_cubit.dart`: re-add `inStockItemIds` field and `addMissingItemsToList` method
5. Run `uv run pytest tests/api/test_api_stock.py` after every backend merge
6. Run `flutter analyze` after every frontend merge

### Development commands
```bash
# Backend: apply migrations
cd backend && uv run flask db upgrade

# Backend: run stock tests only
cd backend && uv run pytest tests/api/test_api_stock.py -v

# Frontend: analyze
cd kitchenowl && flutter analyze

# Frontend: regenerate localization (after editing app_en.arb)
cd kitchenowl && flutter gen-l10n
```
