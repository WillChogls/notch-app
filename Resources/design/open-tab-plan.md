# OFF-25: Which tab the panel opens to

Next action: god approves (2 min), then sends section 3 to Oscar.

Plan only (amended 2026-11-23). Route: Pam → god → Oscar (15 min) → Jim (about 40 min) → Dwight → human test.

## What the app does today (checked in code)
- `NotchModel.tab` starts at Home and is never reset when the panel closes. So today it already behaves as "last used", but only within one run. After a relaunch it opens on Home. (Amendment below: the human wants Last used to survive a relaunch.)
- The panel opens only on hover over the notch (`setHovering`) or on a file drag (`setDropTargeted`, which sets the tab to Shelf). A click on the menu bar capsule opens Settings only, not the panel.
- The Shelf tab has two modes, Files and Clipboard (`shelfMode`, session only, starts on Files).
- The Office tab already shows an offline state when Munder Difflin is missing (pet asleep, "Office offline").

## 1. Decisions

| Question | Decision | Why |
|---|---|---|
| Options (menu) | **Last used**, **Home**, **Files**, **Clipboard**, **Office** | Files and Clipboard are separate entries, so the human can pick the clipboard directly. That also answers "should Shelf remember Files vs Clipboard": a fixed choice does not remember, it opens exactly what it says. |
| Default | **Last used** | Same as today within a run. Changed by the human's request: it now also survives a relaunch (next row). |
| Does Last used survive a relaunch? | **Yes (amended on the human's request).** The last tab is saved in UserDefaults under `lastTab` as one string: `home`, `files`, `clipboard` or `office`. It is written whenever the tab or the Shelf mode changes (including a file drag, which lands on Files) and restored when the app launches. Restore rules: `clipboard` with Clipboard history off becomes `files`; a missing or unknown value becomes `home`. | One small string, no content stored. First ever launch (nothing saved) still opens on Home, as today. |
| What "Last used" does for Shelf | Shelf reopens on whichever mode (Files or Clipboard) it was last on, this run. | Same as today. |
| Fixed choice, when it applies | Every time the panel goes from closed to open. The tab is set in the same step as opening, so there is no flash of the old tab. Switching tabs while open still works and stays until the panel closes. | Predictable: closed means reset. |
| File drag | **Shelf wins, always**, with Files mode. | It already does; keep it. A drag is an explicit intent. The setting is skipped for that open. |
| Hover vs click | One rule for both. There is no click-to-open path today. | |
| Office chosen, Munder Difflin offline or not installed | Honour the choice. The tab shows its existing offline state. No fallback to Home. | Predictable and no hidden rule. The Office tab only polls while visible, so the cost is one light check per open. |
| Clipboard chosen but Clipboard history is off | Open the Shelf on Files instead. | The Clipboard view would only say "off". |
| Unknown `openTab` setting value | Treated as Last used. | Safe default. |

## 2. Where in Settings
General card, a new row between **Widget** and **Open at login**: label "Open to" on the left, a menu picker on the right (5 entries, too wide for a segmented control). Same 44 pt row and divider as the others. Key: `@AppStorage("openTab")`, default `"last"`.

## 3. Brief for Oscar (about 15 min)
Output: a short addendum `Resources/design/open-tab-spec.md` plus a mockup PNG of the General card with the new row (menu closed, and menu open showing 5 entries with the current one checked). Dark only, match the existing rows. Then re-shoot the README Settings image: `Resources/readme/feature-settings-dark.png` and its alt text, so it shows the new row. Say the exact row label, the menu item labels, and the order (Last used, then a divider, then Home, Files, Clipboard, Office).

## 4. Build steps for Jim (about 40 min)
Contract: build to `build/` only. No install, no commit, no push. No new permissions or dependencies. Hive untouched.
1. Settings row in `Sources/Notch/Settings.swift` per Oscar's spec. `@AppStorage("openTab")`, default `"last"`.
2. A small enum (`OpenTab`: last, home, files, clipboard, office) with the stored string, label, and a pure function that returns (tab, shelfMode) or nil for "leave as is".
2a. **Last used survives restart.** In `NotchModel`, add `didSet` on `tab` and `shelfMode` that writes one UserDefaults string `lastTab` (`home` / `files` / `clipboard` / `office`; Shelf plus Clipboard mode is `clipboard`, Shelf plus Files mode is `files`). In `init`, restore it into `tab` and `shelfMode` through one pure function `restore(saved: String?, clipboardOn: Bool) -> (Tab, ShelfMode)`: `clipboard` with history off gives Files; a missing or unknown value gives Home. Restore must not rewrite the value before it is read. Read Clipboard history from the `ClipboardHistory.defaultsKey` setting.
3. In `NotchModel.reevaluate()`, in the closed → open branch, before `self.state = .open`: if the panel was not opened by a drag (`dropTargeted` false), apply the choice. Clipboard with history off becomes Files. Last used and unknown values change nothing.
4. Self-check: the apply function for all 5 values plus an unknown string and the clipboard-off fallback; and `restore` for home, files, clipboard (history on), clipboard (history off), office, nil and a junk string.
5. README: update the Settings image reference and one line describing the option, using Oscar's new image.
6. Build with `./build.sh` into `build/`.
7. Send to Dwight for testing.

## 5. Checklist for Dwight (10 items)
1. Fresh install, nothing saved, setting untouched: opens on Home. Switch to Office, move away, hover again: still Office.
2. Home chosen: switch to Office, move the pointer away until closed, hover again: opens on Home.
3. Files, Clipboard, Office chosen: each opens straight onto its own tab or mode, no flash of another tab.
4. Switch tab while open: it stays until the panel closes, then resets on the next open.
5. Drag a file to the notch with Office or Home chosen: opens on Shelf, Files.
6. Office chosen with Munder Difflin closed (or its hive folder renamed): shows the offline state, no crash, no hang.
7. Clipboard chosen with Clipboard history off: opens on Files.
8. **Last used survives restart:** with Last used, switch to Office, quit and relaunch: opens on Office. Repeat for Home, Files and Clipboard (Clipboard mode comes back as Clipboard). With Clipboard history turned off before relaunching and Clipboard saved: opens on Files. Delete `lastTab` (`defaults delete`) or write a junk value: opens on Home. With a fixed choice set, relaunch: the fixed choice still applies.
9. Setting a bad value (`defaults write` an unknown string): behaves as Last used.
10. Settings row looks like the mockup (dark, menu checked item correct); README image matches the build. Idle CPU with the panel closed is unchanged, and music is not interrupted by opening.


## Amendment log
- 2026-11-23, human via god: Last used now remembers the tab across a restart (UserDefaults `lastTab`). Changed: the relaunch decision, Jim step 2a and 4, Dwight items 1 and 8.

Dwight reports to god.
