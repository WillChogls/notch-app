# OFF-25 spec: "Open to" row in Settings → General (v1.1)

v1.1: the Widget row is now a menu too (the human asked for it), so both rows match.

Next action: Jim builds the row per this spec (plan: open-tab-plan.md, section 4).

Mockup: `open-tab-mockup.png` (1: menus closed, 2: Open to open). Both Widget and Open to show as menu buttons. Dark only. No new colours; it uses the system controls.

## Row
- Where: the General card, between the **Widget** row and **Open at login**, with a `Divider()` above and below, like the other rows.
- Code shape, same as the Widget row:
  ```swift
  HStack {
      Text("Open to")
      Spacer()
      Picker("Open to", selection: $openTab) { … }
          .pickerStyle(.menu).labelsHidden().fixedSize()
  }
  .frame(height: 44)
  ```
- Label: **Open to**. The system font at 13pt, like the other row titles.
- Control: a pop-up menu button showing the current choice plus the up/down chevrons, right-aligned to the same edge as the switches and segmented controls. Don't style it yourself: the system draws it. The mockup only approximates the bezel.
- `@AppStorage("openTab")`, default `"last"`.

## Menu items, in this order
1. **Last used** (`last`)
2. a divider: `Divider()` inside the Picker content
3. **Home** (`home`)
4. **Files** (`files`)
5. **Clipboard** (`clipboard`)
6. **Office** (`office`)

The current item gets the system checkmark, which a menu Picker does by itself. The labels are exactly as written: no "Shelf", no "Files tab".

## Widget row (changed: segmented → menu)
- Same row, same place (under Music app). In `Settings.swift`, change only `.pickerStyle(.segmented)` to `.pickerStyle(.menu)`. Keep `.labelsHidden().fixedSize()`, the 44pt frame, and the `.onChange` that asks for Location when Weather is picked.
- Items: the existing `WidgetKind.allCases` labels, in order: **Office, Calendar, Clock, Weather**. No divider. The current item is checked.
- The button sits at the same right edge as Open to, so the two menus line up.

## Accessibility
The Picker's label "Open to" is read by VoiceOver: "Open to, Last used, pop-up button". No extra work is needed.

## README
`Resources/readme/feature-settings-dark.png` has been re-rendered with both menu rows (Widget: Office, Open to: Last used), at the same 1760×1120 frame. The window is drawn at 370pt wide (was 400) so the taller window keeps its margins. The alt text is updated in README.md.
