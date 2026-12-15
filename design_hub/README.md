# Raptor design hub

The living version of the Raptor design system. Every component you see here
is the real Flutter widget from `packages/raptor_ui`, the same code the app
uses, so the hub can't show something the app doesn't have.

## Open it

- **VS Code:** Run and Debug → **Design hub** → ▶. It reads the git history
  first, then opens Chrome.
- **Terminal:** `./design_hub/run_hub.sh`

## Publish it

The hub is hosted on Firebase Hosting (free Spark plan). Anyone with the link
can open it. To publish the current state of the code:

```sh
./design_hub/deploy_hub.sh
```

It runs the tests, rebuilds the history from git, builds the web app and
deploys it. The online history stops at the last deploy.

First time only:

1. `npm install -g firebase-tools`
2. `firebase login`
3. In `design_hub/`: `firebase use --add` and pick the Firebase project. This
   writes `.firebaserc`; commit it.

## What's in it

| Page | What it shows |
| --- | --- |
| Overview | Principles, open Figma points, recent changes, every component |
| Foundations | Colours, type, spacing, radius, elevation, icons, logo, read straight from the tokens in code |
| Component pages | **Overview** (live playground with copyable Flutter and React Native code, every state), **Specs**, **Guidelines**, **Accessibility**, **History** |
| Changelog | Every commit that changed the design system, with the components it touched |
| Patterns → Screens | Screens assembled only from components (the future Flows section) |

The sidebar follows `docs/design-system/raptor-design-system-v2.html`.
Press `/` to filter. **Figma** marks components drawn in Figma; **Planned**
marks components that are in the HTML but not in code yet.

## Code in the playground

Next to the options, each playground shows the code for what's on screen, in
Flutter or React Native, with a Copy button. The playground describes the
component once (`k.code(...)` in `entries_*.dart`) with the same values as the
preview, so the code can't drift from what you see. Every Flutter snippet is
real `raptor_ui` code.

There is no React Native package yet. The React Native tab shows its planned
API (`@raptor/ui-native`): the same components and props, written the React
Native way. The mapping rules are at the top of `lib/catalog/code.dart`.

## History and tickets

History comes from git, so it's always true. Each component page lists the
commits that changed its source file(s): who, when, what and the commit
link. Mention a ticket in the commit message and it becomes a link:

- `#12` → GitHub issue or pull request 12
- `RAP-42` → a tracker key; to make these clickable run
  `dart run tool/generate_history.dart --ticket-url=https://your-tracker/browse/`

`assets/generated/history.json` is rebuilt every time the hub starts and is
never committed. Author emails are never written to it.

## Adding a component

1. Build it in `packages/raptor_ui/lib/src/components/<name>.dart` and
   export it from `packages/raptor_ui/lib/raptor_ui.dart`.
2. Add a `HubEntry` in `design_hub/lib/catalog/entries_*.dart` with
   `sourcePaths`, examples and a playground. In the playground, read every
   knob first, then call `k.code(...)` with the same values (see Button).
   Guidance text lives in `design_hub/lib/catalog/docs.dart`.
3. Run `flutter test` in `design_hub/`. It fails if a component file has no
   hub page, if a page points to a file that doesn't exist, if any example
   throws while rendering, or if a playground has no code.
