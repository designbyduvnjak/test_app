# docs

Design inputs for this app. Claude reads these files when building features
and the component library in code.

## What goes here

- **HTML component library**: the reference components to recreate in Flutter
- **MVP scope**: what the first version must and must not include
- **Design guidelines**: colours, typography, spacing, tone, and so on
- Any other briefs, specs or references

Subfolders are fine, for example `docs/components/` or `docs/guidelines/`.

## How git treats this folder

Everything in `docs/` is saved with each commit and uploaded to GitHub,
like the rest of the project. Nothing in it is ignored, except macOS
`.DS_Store` files.

Don't put passwords, API keys or other secrets here.
