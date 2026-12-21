---
name: feature-done
description: Wrap up a finished feature. Check it, split the work into small, clear commits, push the branch, open a pull request into develop and merge it, after one go from the user. Use when the user types /feature-done or says a feature is finished, for example "home page is done", "wrap up this feature", "ready to push", "commit and push the home screen".
argument-hint: "[feature name, e.g. home-screen]"
---

# Feature done

The project's history on GitHub should show the app being built one finished feature at a time, each in small, clear steps. Reviewers read the pull requests and commits, so write every commit message and PR as something they will read.

Feature: $ARGUMENTS. If no name was given, work it out from the changes and confirm it with the user.

## 1. Check that it is really done

- Compare the work with the feature's section in `docs/Raptor-PRD.md` and its Figma screen. List anything missing or different.
- If a decision made while building changed or added behaviour, check that the PRD section and its Decision log (§14) were updated (the PRD asks for this).
- Run `flutter analyze` and `flutter test` (commands in CLAUDE.md). If `packages/raptor_ui` changed, run the design hub tests too. Don't run `dart format` on the project (see CLAUDE.md).
- Read the whole diff for leftovers: `print`/`debugPrint`, commented-out code, stray TODOs (`TODO(product):` for open PRD items is fine), secrets and unrelated edits.
- If anything fails or is missing, stop and report it. Don't push a broken or half-done feature.

## 2. Plan the commits

If the work was already committed in steps while building, review those commits. Otherwise split the uncommitted changes into commits that tell the story of how the feature was built, in build order. For example:

1. `feat(design): add bill row and spending chart components`: the design system pieces it needed
2. `feat(core): add expense and bill models`: data and models, with their tests
3. `feat(home): work out what's left this month`: logic, with its tests
4. `feat(home): build the home screen`: the screen, with its widget tests
5. `feat(app): open the app on the home screen`: wiring

Rules:

- Each commit must build and pass its tests on its own. A test goes in the same commit as the code it tests.
- Use Conventional Commits from CONTRIBUTING.md: imperative, under about 70 characters. Add a body when the reason isn't obvious.
- Two to six commits per feature is typical. No "WIP", "fixes", "final" or "update files".
- Changes that aren't part of this feature go in their own commit or stay out. Ask which.
- A file can't be split between commits (interactive staging isn't available). If one file mixes two concerns, put it in the first commit that needs it.

## 3. Check the branch

- The feature belongs on `feature/<name>` (or `design/`, `fix/`) made from `develop`.
- If the work is on another branch, propose a move. When it depends on work that isn't merged yet, branch from the current branch and say which pull request has to merge first.
- Never commit to `main` or `develop`.

## 4. Show the plan and wait for one go

Show the user the branch name, each planned commit (message and files), which checks passed, and the PR title. Then ask for a go.

That one go covers steps 5 to 7: committing, pushing, opening the PR and merging it. Don't ask again between them. Stop and ask again only if a check fails, a command is blocked, or something differs from the plan you showed. Everything pushed is visible to everyone who can see the repo.

## 5. Commit and push

- Create or change branches with `git switch` (`git switch -c <branch>`).
- Stage each commit's files by name (`git add <paths>`, never `git add -A` or `git add .`). Check `git status` after every commit.
- After the last commit, run `flutter test` again, then `git push -u origin <branch>`.

## 6. Open the pull request

- Check for an open PR first: `gh pr view <branch>`. If there is one, pushing has already added the new commits to it. Update its description with `gh pr edit` if it no longer matches.
- Write the PR text from `.github/pull_request_template.md`: What changed, Why, Screenshots, How to test, Checklist. Keep it short and concrete, and link the PRD section. Save it in the scratchpad and open the PR with `gh pr create --base develop --head <branch> --title "<title>" --body-file <file>`. Use the PATH from CLAUDE.md.
- For screenshots: if a simulator is running, save one with `xcrun simctl io booted screenshot <file>.png` in the scratchpad. `gh` can't upload images, so give the user the file's full path. They can drag it into the PR on GitHub, also after it is merged.

## 7. Merge

- Check that the PR targets `develop` (`gh pr view <number> --json baseRefName`). If it targets anything else, stop and ask.
- Wait for GitHub's checks: `gh pr checks <number> --watch`. If any check fails, stop and report it. Never merge with a failing check.
- If it depends on another open PR, merge that one first.
- Merge with a merge commit and delete the branch: `gh pr merge <number> --merge --delete-branch`. Never use `--squash` or `--rebase`. `develop` keeps every step commit, and the merge commit groups them, so the history graph shows each feature as its own branch (CONTRIBUTING.md, step 5).
- Then `git switch develop && git pull`. Check that `flutter test` still passes on `develop`.

## 8. Report

- Tell the user what was merged: the PR link, its commits, and the new commit on `develop`.
- The next feature's branch starts from this updated `develop`.
- If `packages/raptor_ui` changed, ask whether to redeploy the design hub (`design_hub/deploy_hub.sh`).
