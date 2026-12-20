# Inventory App

A simple offline inventory app built with Flutter, using a feature-first Clean Architecture.

## Features

- Items: create, edit, delete, search by name or SKU
- Categories: group and filter items
- Stock in / stock out with a reason and an optional note
- Full stock history per item (every quantity change is recorded)
- Low-stock and out-of-stock indicators and filter

## Getting started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates *.g.dart / *.freezed.dart
flutter run
flutter test
```

Re-run `build_runner` after changing a Drift table, a DAO, or a `@freezed` class
(or keep `dart run build_runner watch -d` running).

## Architecture

```
presentation ──▶ domain ◀── data
```

| Layer | Contains | May import |
|---|---|---|
| **domain** | Entities, repository interfaces, use cases. Pure Dart. | `core/result`, `core/error`, `core/utils` |
| **data** | Drift DAOs, row ↔ entity mappers, repository implementations | domain, `core/database` |
| **presentation** | Screens, widgets, Riverpod controllers | domain, the feature's `*_providers.dart` |

Each feature has a composition root (`inventory_providers.dart`, `categories_providers.dart`).
It is the only file that pairs an interface with its implementation. Tests override these
providers to swap in fakes.

```
lib/
├── app/                    # MaterialApp, routes, router
├── core/
│   ├── database/           # Drift tables + AppDatabase
│   ├── error/              # sealed Failure types
│   ├── presentation/       # ActionController base class
│   ├── result/             # Result<T> = Ok | Err, guard()
│   ├── theme/ utils/ widgets/
└── features/
    ├── inventory/
    │   ├── domain/         # Item, StockMovement, ItemRepository, SaveItem, AdjustStock
    │   ├── data/           # ItemsDao, mappers, ItemRepositoryImpl
    │   ├── presentation/   # controllers, screens, widgets
    │   └── inventory_providers.dart
    └── categories/         # same shape
```

### Key decisions

- **Riverpod** for state management and dependency injection. Data is streamed from Drift
  (`watch()` → `StreamProvider`), so the UI updates by itself after every write.
- **`Result<T>` instead of exceptions.** Repositories never throw. Storage errors are turned
  into `Failure`s at the data boundary (`guard`). The UI pattern-matches on `Ok` / `Err`.
- **Quantity only changes through movements.** `ItemRepository.update` ignores
  `quantity`. Stock changes go through `AdjustStock` → `recordMovement`, which writes the
  movement and the new total in one transaction, so history and quantity always agree.
- **Use cases only where there is logic** (`SaveItem`, `AdjustStock`, `SaveCategory`).
  Plain reads and deletes call the repository directly to avoid pass-through classes.
- **Injected `IdGenerator` and `Clock`** keep use cases deterministic in tests.

## Testing

| Kind | Location | Notes |
|---|---|---|
| Unit | `test/features/*/domain` | Use cases with a `mocktail` repository |
| Repository | `test/features/*/data` | Real SQL on an in-memory Drift database |
| Widget | `test/features/*/presentation` | Full app with fake repositories |

## Schema changes

Bump `schemaVersion` in `lib/core/database/app_database.dart` and add a step to
`MigrationStrategy.onUpgrade`.
