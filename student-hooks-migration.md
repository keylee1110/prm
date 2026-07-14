# Student hooks migration

## Goal
Move API and server-state logic from every FE student page into Flutter repositories and Riverpod providers, with usable mobile screens.

## Tasks
- [x] Normalize Dio base URL and API error handling.
- [x] Add typed student models, repository methods, and Riverpod providers.
- [x] Build Dashboard, My Group, My Tasks, and Profile screens.
- [x] Build Kanban screens for issues, requirements, and group tasks.
- [x] Build GitHub Stats, SRS Documents, and Progress Reports screens.
- [x] Add adaptive phone/tablet navigation and preserve screen state.
- [x] Add parsing/widget tests and run format, analyze, test, and mobile audit.

## Done When
- [x] Student screens no longer own initial API-fetch state.
- [x] Loading, empty, error, retry, and refresh states are available.
- [x] `flutter analyze` and `flutter test` pass.

## Notes
- API URL is supplied through `--dart-define=API_BASE_URL=...`.
- Auth tokens remain in secure storage.
