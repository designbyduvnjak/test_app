# Contributing

This is how design and development work together on this project: which
branch work happens on, how changes get reviewed, and how they ship.

The team: one product designer and three front-end developers.

## Branches

```
main          production; only release merges from develop
  └── develop     integration; deploys to staging
        ├── design/button-states
        ├── feature/onboarding-flow
        └── fix/card-padding
```

| Branch | Purpose | Who merges into it |
|---|---|---|
| `main` | What users have. Every merge is a release. | Release PR from `develop` only |
| `develop` | Reviewed, finished work, and the default branch. Deploys to staging. | Pull requests from task branches |
| task branches | One task each. They don't live long. | The author, by opening a PR |

Nobody commits directly to `main` or `develop`.

### Naming task branches

`<type>/<short-description-with-dashes>`

| Prefix | Use for | Example |
|---|---|---|
| `design/` | Visual and UX changes: tokens, components, layout, copy | `design/primary-button` |
| `feature/` | New functionality | `feature/login-screen` |
| `fix/` | Bug fixes, including visual bugs | `fix/text-overflow-on-card` |
| `docs/` | Changes to `docs/` or other documentation | `docs/mvp-scope` |
| `chore/` | Tooling, config and housekeeping | `chore/team-workflow` |

## Workflow

1. **Start from the latest `develop`.**
   ```
   git checkout develop
   git pull
   git checkout -b design/primary-button
   ```
2. **Commit in small, meaningful steps.** Each commit should describe one
   change (see the message format below).
3. **Push the branch and open a pull request into `develop`.** Fill in the
   template, and add before/after screenshots for any visual change.
4. **Review.**
   - Every PR gets automatic checks on GitHub: `flutter analyze` and the app
     and design hub tests (`.github/workflows/checks.yaml`). Fix anything
     they flag before merging; a PR merges only when they pass.
   - Design PRs: at least one developer reviews them for implementation
     quality, reuse of existing components, and performance.
   - Feature PRs that touch UI: the designer reviews them against the
     design guidelines in `docs/`.
   - CodeRabbit, an AI reviewer, also reviews PRs into `develop`. If it
     hasn't started a few minutes after the PR opens or after a push, comment
     `@coderabbitai review` on the PR. Fix or reply to its comments the way
     you would a teammate's. It adds to the reviews above and doesn't replace
     them. Its settings are in `.coderabbit.yaml`.
5. **Merge.** Use "Create a merge commit", then delete the branch. `develop`
   keeps every commit of the task, and the merge commit groups them, so the
   history shows each task and the steps it was built in.
6. **Release.** When `develop` has been checked on staging, open a PR from
   `develop` into `main` titled `Release vX.Y.Z`, then tag the merge.

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org):

```
<type>(<scope>): <what changed, in the imperative>
```

| Type | When |
|---|---|
| `feat` | New user-facing behaviour or UI |
| `fix` | Bug fix |
| `refactor` | Code change that doesn't change behaviour |
| `docs` | Documentation only |
| `test` | Tests only |
| `chore` | Tooling, config, dependencies |

For design work, use the `design` scope so it's easy to find in the history:

```
feat(design): add primary button component
fix(design): increase contrast of secondary text to meet WCAG AA
refactor(design): move colours into theme tokens
```

## Design inputs

`docs/` holds the source material for design decisions: the HTML component
library, the MVP scope, and the design guidelines. Changes to these go
through a `docs/` branch and a PR like any other change, so the team sees
when the guidelines change.
