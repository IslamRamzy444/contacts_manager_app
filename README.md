# Contacts Manager

An offline-first Flutter contacts management application developed for the Flutter Developer take-home assignment. It uses the [DummyJSON Users API](https://dummyjson.com/docs/users) and Hive for persistent local storage.

## Demo

[Watch the application demo on Google Drive](https://drive.google.com/file/d/1phLR7PBxJAxmtNPFskcU_Wx-8T7hKyqF/view?usp=sharing)

## Features

- Paginated contacts list with avatars, names, email addresses and phone numbers.
- Pull-to-refresh, debounced search and offline search of cached contacts.
- Contact details and validated create/edit forms.
- Optimistic deletion with confirmation.
- Persistent local contacts and a synchronization queue with pending and failed operation summaries.
- Automatic synchronization on connectivity recovery, exponential backoff and manual retry.
- Loading, empty and error states with retry actions.
- **Bonus:** persistent light and dark themes using a global Cubit and Hive.

## Getting started

### Requirements

- Flutter stable SDK and Dart with null safety.
- Android Studio or VS Code with Flutter tooling.
- An Android emulator or physical device for mobile testing.
- No API key is required.

**Flutter version used:** <!-- Replace with the exact version from flutter --version --> Pending local verification (`flutter --version`).

### Setup and run

From the root of the cloned repository:

```bash
flutter --version
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

To create a debug APK:

```bash
flutter build apk --debug
```

The APK is generated at `build/app/outputs/flutter-apk/app-debug.apk`.

## Architecture

The application follows feature-based Clean Architecture with MVI-style state management using Cubit. Repository and data source contracts separate business logic from implementation details.

```mermaid
flowchart TD
    UI[Presentation: Views] --> VM[Cubit / ViewModel]
    VM --> UC[Domain: Use Cases]
    UC --> RC[Domain: Repository Contracts]
    RC --> RI[Data: Repository Implementations]
    RI --> LC[Local Data Source Contract]
    RI --> AC[Remote Data Source Contract]
    LC --> H[Local: Hive Contacts and Sync Queue]
    AC --> API[API: Retrofit and Dio]
    API --> DJ[DummyJSON]
    SC[Sync Coordinator] --> UC
```

### Project structure

```text
lib/
├── config/                  # DI, response and error abstractions
├── core/                    # Shared application infrastructure
│   ├── network/             # Connectivity monitoring
│   ├── providers/           # Global theme Cubit
│   ├── resources/           # Colors and assets
│   ├── router/              # GoRouter configuration
│   ├── sync/                # Synchronization coordinator
│   ├── theme/               # Light and dark themes
│   └── utils/               # Validators and clock abstraction
├── features/contacts/
│   ├── api/                 # Retrofit client and remote implementation
│   ├── data/                # DTOs, contracts and repository implementations
│   ├── domain/              # Entities, repository contracts and use cases
│   ├── local/               # Hive models and local implementations
│   └── presentation/        # Views, widgets, events, states and Cubits
└── main.dart

test/                        # Unit and widget tests
```

### Technology choices

| Technology | Purpose and rationale |
| --- | --- |
| Flutter / Dart | Cross-platform UI and null-safe application code |
| flutter_bloc (Cubit) | Explicit state transitions, predictable UI updates and testable MVI-style intents without `setState` |
| Hive | Lightweight persistent local database for contacts, queue entries and settings; supports offline access |
| Dio / Retrofit | Typed API requests and centralized networking/error handling |
| GetIt / Injectable | Dependency injection and replaceable implementations for testing |
| GoRouter | Centralized navigation |
| connectivity_plus | Connectivity signals used to schedule synchronization; actual requests determine network success |
| json_serializable | JSON serialization of API models |
| Mocktail / flutter_test | Mocked dependency unit tests and widget tests |

## Offline-first and synchronization

Hive is the intended source of truth for contacts. The repository reads cached data first and merges remote pages into local storage, preserving locally modified records and deletion tombstones. Cached data remains available without a connection; contacts never downloaded cannot be retrieved offline.

Create and edit operations write to Hive and enqueue a persistent operation. Deletion hides an existing contact immediately using a tombstone. The sync coordinator observes connectivity and queue summaries, and schedules pending work. Successful operations are acknowledged locally and removed from the queue.

DummyJSON simulates mutations without persisting them on the server. Locally created contacts therefore retain stable negative IDs rather than adopting the simulated server ID. Local edits remain protected even after synchronization. Edits to negative-ID contacts use the simulated create endpoint again, and deletion of these contacts is local-only.

### Conflict resolution

The queue is keyed by contact ID, with at most one operation per contact. The latest local contact data is used for synchronization.

| Sequence | Resolution |
| --- | --- |
| Create offline, then edit | Retain a create operation using the latest saved fields |
| Create offline, then delete | Remove the local contact and cancel its queued creation |
| Edit repeatedly | Replace the previous queued operation with the latest update |
| Edit an existing contact, then delete | Replace the update with a delete and retain a tombstone |

For example, if a user creates a contact offline and changes its phone number before reconnecting, the queue sends the latest contact information in a single simulated create request rather than creating two contacts.

### Retry policy

- Non-network failures use exponential backoff: 5, 10, 20 and 40 seconds before subsequent attempts (configured cap: 5 minutes).
- After five failed attempts, the operation is marked failed and exposed through the sync summary; the user can retry manually.
- Network failures defer pending work for 15 seconds without consuming a normal retry attempt.
- A remote 404 during deletion is treated as an already completed deletion.

## Persistent light and dark themes

`ThemeViewModel` extends `Cubit<ThemeMode>` and is provided above the root application in `main.dart`. `MaterialApp.router` observes the Cubit through `BlocBuilder` and applies `AppTheme.lightTheme` or `AppTheme.darkTheme`.

The selected mode is saved in a Hive settings box and restored on startup. Light mode is the default. Colors and styles are centralized in `AppColors` and `AppTheme`.

## Testing

Run static analysis and the full test suite:

```bash
flutter analyze
flutter test
```

Generate line coverage:

```bash
flutter test --coverage
```

The coverage report is written to `coverage/lcov.info`. Tests cover repository behavior, local and remote data sources, synchronization and retry logic, validators, presentation state, contact form interactions, navigation and theme persistence.

### Coverage

| Scope | Line coverage |
| --- | --- |
| Data layer | Pending measurement |
| Domain layer | Pending measurement |
| Overall | Pending measurement |

<!-- Replace these values with measured coverage from the final lcov.info. Exclude generated files consistently and disclose that choice. -->

The last reported run had 145 passing and two failing sync-coordinator tests. Corrections were prepared for both failures; the final suite must be rerun to confirm the result.

## Implementation status and known limitations

The core list, search, details, create/edit/delete, synchronization and theme features are implemented in the source. Final device and regression verification remains necessary.

- DummyJSON does not persist mutations across devices or installations. Hive preserves them on the current installation.
- Offline search is limited to cached contacts. Combining remote pagination with local creations and edited search results has edge cases that need further testing.
- If a local cache write fails, the repository can fall back to downloaded data; this is an exception to strict local-only reads.
- Contacts and queue entries live in separate Hive boxes. Rollback handles some ordinary write failures but is not a crash-safe transaction.
- Concurrent edits and synchronization are not fully atomic. Queue growth detection based on pending counts may miss a replacement operation until another sync trigger occurs.
- First-launch offline behavior, connection loss during sync, rapid search, duplicate submission and small-screen/text-scaling behavior should be included in final device verification.
- Optional CI, cursor pagination and golden tests are not included in this submission.

## Assumptions

- The application is a single-device demonstration using a simulated public API, not a production multi-user CRM.
- A valid first name, email and phone number are required for create/edit; last name is optional.
- Connectivity status is a scheduling hint rather than a guarantee of server availability.
- The local database is retained across normal app restarts; clearing app data removes locally stored changes and preferences.
