# Raptor

Household expense tracker, built in Flutter for iOS and Android.

- Product spec: [docs/Raptor-PRD.md](docs/Raptor-PRD.md). Read its "For Claude Code" note.
- Screens: Figma, linked from [docs/README.md](docs/README.md).
- Design system: `packages/raptor_ui` (tokens and components), previewed in `design_hub/`.
- App code: `lib/core/` for shared models and data, and `lib/features/<feature>/` for each screen. Tests mirror this under `test/`.

## Commands

Flutter and the GitHub CLI (`gh`, already logged in) are on the PATH through `~/.zshrc`. If a command isn't found, VS Code was opened before that change: restart it.

| What | Command |
|---|---|
| Static checks | `flutter analyze` |
| App tests | `flutter test` |
| Design hub tests | `cd design_hub && flutter test` |
| Open a pull request | `gh pr create --base develop` |
| See open pull requests | `gh pr list` |
| See a pull request's checks | `gh pr checks <number>` |

GitHub runs static checks and both test suites on every pull request (`.github/workflows/checks.yaml`). The lint rules are Very Good Analysis; the few that are turned off, and why, are in `analysis_options.yaml`.

Don't run `dart format` on whole folders. The code is written with longer lines than its default of 80, so it would rewrite almost every file. Match the style of the file you are editing.

## Git workflow

The team workflow is in [CONTRIBUTING.md](CONTRIBUTING.md). In short:

- Use one branch per feature, made from `develop`: `feature/<name>`, `design/<name>`, `fix/<name>`, `docs/<name>` or `chore/<name>`.
- Write commit messages as Conventional Commits, in the imperative: `feat(home): show what's left this month`.
- Never commit or push to `main` or `develop` directly. Changes reach `develop` only by merging a pull request, always as a merge commit (never squash or rebase), so each feature shows as its own branch in the history.
- Change branches with `git switch` (`git switch -c <branch>` to create one), not `git checkout`.
- `.claude/settings.local.json` lets git, `gh` and Flutter commands run without asking, and blocks force-pushes, pushes to `main`/`develop`, `git reset --hard` and `git add -A`. Don't work around a blocked command: ask the user.

### While building a feature

Commit each working step on the feature branch as you go: for example a model with its tests, then a component, then the screen. Each commit must pass `flutter analyze` and `flutter test`. Commit locally only. Don't push until the feature is done and the user agrees.

### When a feature is finished

Once the feature works, its tests pass and nothing is left on its list, run the `/feature-done` checklist (`.claude/skills/feature-done/SKILL.md`) up to its plan, then ask the user for a go.

**One go per feature:** the user's go covers committing, pushing, opening the pull request and merging it into `develop`. Don't ask again between those steps. Stop and ask again only if a check fails or something differs from the plan you showed. Never push or merge without a go for that feature.
