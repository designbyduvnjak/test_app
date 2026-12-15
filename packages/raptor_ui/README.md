# raptor_ui

The Raptor design system in code: tokens, icons, the Figtree font and every
component. The app and the design hub both depend on this package, so a
change here shows up in both.

```dart
import 'package:raptor_ui/raptor_ui.dart';

RaptorButton(label: 'Save expense', onPressed: save);
```

- `lib/src/tokens/` colours, type, spacing, radius, elevation, motion
- `lib/src/icons/` line icons and category glyphs
- `lib/src/components/` one file per component, so each has its own history
- `fonts/` Figtree (SIL Open Font License, see `fonts/OFL.txt`)

Browse everything in the design hub: `./design_hub/run_hub.sh`.
