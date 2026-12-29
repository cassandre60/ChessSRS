# Upstream dependency evaluation — 2026-12-29

Stream K research artifact (source: `fvm flutter pub outdated` on a fresh
`origin/main` checkout at `5254f01ea`, plus upstream `lichess-org/mobile`
`pubspec.yaml` on `main`). Companion to the advisory issue.

## Headline

- 75 resolved packages, **24 direct deps behind latest**.
- **0 discontinued, 0 retracted, 0 affected by a known advisory** — no
  security-driven upgrades are pending.
- Flutter SDK: fork pins `3.47.7` / sdk `^3.12.2`; upstream pins
  `3.50.4` / `^3.14.2` ("updated with every new flutter stable release").
  SDK tracks upstream's rolling policy; not urgent.

## Category A — routine wins, already resolvable (no pubspec edit)

`fvm flutter pub upgrade` picks these up today; CI Tests is the gate.

| Package | Current | Upgradable |
|---|---|---|
| app_settings | 9.0.1 | 9.1.0 |
| cronet_http | 1.10.1 | 1.10.3 |
| cupertino_http | 3.1.1 | 3.3.0 |
| cupertino_ui | 1.1.6 | 1.1.8 |
| deep_pick | 1.3.0 | 1.4.0 |
| fast_immutable_collections | 12.0.0 | 12.1.0 |
| file_picker | 13.3.2 | 13.6.3 |
| fl_chart | 1.3.0 | 1.3.2 |
| flutter_svg | 2.3.2 | 2.6.0 |
| http | 1.6.0 | 1.7.0 |
| material_ui | 1.10.0 | 1.14.0 |
| path_provider | 2.1.6 | 2.1.7 |
| sqflite | 2.4.5 | 2.4.8 |
| sqflite_common_ffi | 2.4.5 | 2.4.8 |
| uuid | 4.6.0 | 4.7.0 |

Caution: `pub upgrade` also takes transitive majors that constraints already
allow — notably `built_collection` 5.1.2 → **6.0.0**. Expect that in the same
resolution; the persistence/DB suites are the place it would bite.

## Category B — upstream-parity majors (fork lags where upstream already moved)

Every major the fork lags on has already been adopted by upstream
`lichess-org/mobile` main. Aligning is lower-risk than the version jump
suggests (upstream ported the call sites) and reduces fork-merge friction.

| Package | Fork | Upstream main | Notes |
|---|---|---|---|
| chessground | 10.3.0 | ^11.1.2 | board rendering; visual diff check needed |
| dartchess | 0.14.0 | ^0.15.1 | core chess logic; FEN/rules API surface |
| flutter_appauth | 12.1.0 | ^13.0.0 | retained optional Lichess sign-in |
| flutter_slidable | 4.0.3 | ^5.2.0 | list gestures |
| popover | 0.4.0 | ^0.5.1 | menus/popovers |
| sound_effect | 0.2.0 | ^0.3.0 | move sounds |
| cupertino_icons | 1.0.9 | ^2.0.0 | icon font swap |

## Category C — divergent lineage: do NOT chase pub latest

- `flutter_markdown_plus`: fork on pub `^1.0.12`, pub latest is `2.0.2`, but
  upstream main pins a **git fork** (HaonRekcef @ `74dd63f`). Matching pub 2.x
  would diverge from upstream's actual resolution. If markdown updates are
  needed, mirror upstream's git ref instead.

## Category D — SDK-pinned no-op

- `material_color_utilities`: fork and upstream both `^0.13.0`; latest
  `0.13.1` is unreachable until the Flutter SDK pin moves (comes with the
  next stable bump). No action.

## Scanner noise (for the record)

`upstream.py` emits a lead for **every** declared dependency — including
`sdk:` entries, git `url:`/`ref:` keys, and path deps — with no outdatedness
check; the "78 leads" are all 75 resolved packages plus pseudo-entries. The
real actionable set is the ~24 above. Tightening the finder would edit
`scripts/autonomous/*`, a protected referee path, so it is recorded here for
an owner decision instead of self-served.

## Recommendation

1. Cheap now: Category A `pub upgrade` in a PR where CI Tests runs the full
   suite (remote, per TEST_STRATEGY §2).
2. Next, one package at a time, Category B majors — order by blast radius:
   dartchess → chessground → the rest. Each keeps an eye on upstream's diff
   for the same bump.
3. Skip/hold: flutter_markdown_plus (Category C), SDK/material_color_utilities
   (Category D) until the next Flutter stable.
