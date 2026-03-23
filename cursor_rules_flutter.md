This Flutter project uses:
- feature-oriented folder structure
- Clean Architecture boundaries
- Cubit for presentation state management
- Firebase accessed through data sources and repositories

Rules:
- Do not use Provider, Riverpod, MVVM, or direct Firebase calls in UI widgets.
- Place all feature code under features/<feature_name>/.
- Each feature should follow this structure:
  - presentation/ (pages, widgets, cubit)
  - domain/
  - data/
- Keep business logic out of widgets.
- Repositories handle all external data access (e.g., Firebase).
- Prefer small, incremental edits over broad rewrites.
- When asked to create code, preserve the existing architecture.
- Explain where each new file belongs before generating it.

Workflow (Git / GitHub):
- Do AI-assisted code changes on a **well-named feature branch** (e.g. `feature/photo-club-schema`, `fix/camera-firestore-write`), not directly on `main`.
- **One coherent change-set per branch** when possible (schema, repository, UI screen, etc.), so history and review stay clear.
- Open a **pull request** into `main` for each branch; the instructor expects **many PRs** over the term, not one giant merge.
- PR description should briefly state **what** changed and **how to verify** (run steps, Firebase console checks).
