# B1 - Flutter skeleton (design)

Goal: a runnable Android app with 5 empty tabs, theme, routing, localization (en + hi), error types, logger.

Decisions
- Clean Architecture, feature-first: lib/features/<feature>/{domain,data,presentation}. Only `presentation` exists now; `domain` and `data` are added with the first real feature (YAGNI, git does not track empty folders).
- Riverpod for state and dependency injection (no get_it).
- go_router with StatefulShellRoute.indexedStack: each tab keeps its own navigation state.
- Localization: small hand-written class (lib/core/l10n/app_localizations.dart) with a test that guarantees every key exists in every language. Reason: no local Flutter available and gen-l10n output paths differ between Flutter versions. Can migrate to ARB files later.
- Not added yet (added in the batch that needs them): Freezed, Drift, Supabase, Firebase.
- No secrets in code. Config via --dart-define (AppConfig).

Done when: CI is green (analyze, test) and the debug APK shows 5 tabs on the phone; language menu on Home switches English/Hindi.
