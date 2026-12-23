# Open icon sets for Apple's system icons: trial

PROMPT.md §2.2 item 10 (ADR-0299, ADR-0300): Nashi shows, where iOS shows a
system icon, a similar icon of an openly licensed set, found through a mapping
table. This memo compares four sets and recommends one. It adds no code and no
dependency, and holds no picture and no path data. All observations are of
2026-12-22.

## Recommendation

**Material Symbols, Rounded style**, from
https://github.com/google/material-design-icons at commit
`10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7` (2026-10-23). The repository tags
no Material Symbols release: its last tag, `4.0.0` (2020), is older than the
set. The variable fonts at that commit carry version 2.978. One set is enough.

By the criteria of ADR-0300, in order:

1. License and imitation: Apache-2.0. The set is drawn on Google's own design
   guidelines; the few icons it names for Apple platforms or devices are not
   taken (next section).
2. Coverage without those icons: an icon for all 100 names, 91 matching and 9
   near, and all five marks of the system's controls. Tabler Icons matches two
   names fewer and lacks three, but its matches cover more uses (1,084 against
   1,064), by `square.and.arrow.up`.
3. Weights and filled forms: seven static weights, and a filled form of every
   icon.
4. Reading: filled paths of lines and quadratic curves, with no stroking; the
   least work of the four.

The three styles (Outlined, Rounded, Sharp) have the same names. The comparison
looked at Rounded.

## Icons named for Apple platforms

Material Symbols has icons whose names say they are for Apple's systems or
devices: `ios`, `ios_share`, `arrow_back_ios`, `arrow_back_ios_new`,
`arrow_forward_ios`, `flip_camera_ios`, `page_menu_ios`, `phone_iphone`,
`tablet_mac`, `laptop_mac` and `desktop_mac`. Whether each is drawn after
Apple's icon or device was not established. The decision is that **none of them
is taken**: they are the part of the set most likely to do what PROMPT.md §2.2
item 10 rules out, and doing without them costs little. This is a judgment
about these icons, not a finding that they copy. The set as a whole is kept:
it is Google's set for its own design system, not one made to imitate Apple's.

So `square.and.arrow.up` takes `share`, which has the meaning and a different
look (near); `upload` looks closer but means another action, and meaning comes
first. `iphone` takes `smartphone`. `harness/icon-set` must hold the same rule
for the names after the first 100, and for any other set: Tabler has
`brand-apple`, `brand-safari`, `device-ipad` and the like, Lucide
`app-window-mac`, Phosphor `apple-logo`.

## Method

**Names.** Every `.swift` file of the 20 pinned apps (`apps/PINS.json`) was
parsed with the toolchain's swift-syntax. Counted is each argument labeled
`systemName:` or `systemImage:` whose expression is one string literal without
interpolation. That gives 1,691 uses of 455 different strings (one of them the
empty string, used once). The first 100, by count and then by name, make 1,147
uses (68%). The 100th has 4 uses; 11 more names with 4 uses fall outside by the
tie rule: `minus.circle`, `moon`, `paperplane`, `paperplane.fill`,
`pause.fill`, `photo.on.rectangle`, `plus.circle`, `quote.bubble`,
`rectangle.portrait.and.arrow.right`, `square.and.pencil` and
`wifi.exclamationmark`.

292 arguments are some other expression. Counting also the literals written as
a branch of a ternary or after `??` there gives 1,879 uses of 480 strings and
changes which names reach the first 100, for example `bell`, `bookmark`,
`arrow.down` and `plus.circle`. `harness/icon-set` takes every used name, so
those are its input too. Names built at run time are not counted. ADR-0300
states 460 names in 1,721 uses; its way of counting is not recorded.

**Likeness.** Each candidate was rendered outside the repository and looked at.
Apple's icons were not rendered or looked up: the look an icon must have is
judged from what Apple's name says (shape, badge, `fill`) and the meaning from
the same words. "Yes" is the same meaning and a similar look; "near" is the
meaning with a visibly different look (a part missing, another shape, a stroke
where a filled form is named); "none" is no icon of the meaning. These are one
reader's judgments, not measurements.

## Coverage

Of the 100 names, and of the 1,147 uses they make:

| Set | Yes | Near | None | Uses: yes / near / none | `.fill` names that match (of 19) |
|---|---:|---:|---:|---|---:|
| Material Symbols | 91 | 9 | 0 | 1064 / 83 / 0 | 18 |
| Tabler Icons | 89 | 8 | 3 | 1084 / 48 / 15 | 17 |
| Phosphor | 86 | 10 | 4 | 1068 / 61 / 18 | 18 |
| Lucide | 72 | 26 | 2 | 937 / 200 / 10 | 0 |

No set matches `gear`, `line.3.horizontal.decrease.circle`, `quote.opening`,
`arrowshape.up.circle`, `gearshape.arrow.triangle.2.circlepath` or
`doc.richtext` better than "near". Material Symbols' other near rows are
`xmark.icloud.fill`, `livephoto` and `square.and.arrow.up`.

- **Tabler Icons.** Near: the six above, `xmark.icloud.fill` (no filled form)
  and `applewatch.radiowaves.left.and.right`. None: `bird`, `bird.fill`,
  `network.badge.shield.half.filled`.
- **Phosphor.** Near: the six above, `server.rack`, `arrow.uturn.down`,
  `questionmark` (circled only) and `applewatch.radiowaves.left.and.right`.
  None: `network.badge.shield.half.filled`, `person.badge.key.fill`,
  `exclamationmark.bubble`, `livephoto`.
- **Lucide.** It has no filled forms, so all 19 `.fill` names are near at best. None: `arrow.uturn.down`, `livephoto`.

Marks of the system's controls:

| Mark | Apple's name for the meaning | Material Symbols | Tabler | Phosphor | Lucide |
|---|---|---|---|---|---|
| magnifier | `magnifyingglass` | `search` | `search` | `magnifying-glass` | `search` |
| clear | `xmark.circle.fill` | `cancel`, FILL 1 | `circle-x`, filled | `x-circle`, fill | `circle-x`, near (not filled) |
| close | `xmark` | `close` | `x` | `x` | `x` |
| disclosure | `chevron.right` | `chevron_right` | `chevron-right` | `caret-right` | `chevron-right` |
| back | `chevron.left` | `chevron_left` | `chevron-left` | `caret-left` | `chevron-left` |

## The four sets

"Widely used" is shown by GitHub stars as the repository's API gave them.

### Material Symbols (google/material-design-icons)

- **License, read at the source.** The repository's `LICENSE` is Apache-2.0,
  and its `README.md` offers the icons under it, attribution welcomed but not
  required. It covers every part that would be taken: files under
  `symbols/web/` or `variablefont/`. The fonts' name tables carry a Google
  copyright line and no license field; no `NOTICE` file is at the root.
  Not to be taken: `symbols/ios/`, exports in the file format of Apple's custom
  symbols, which nothing here needs and which was not opened.
- **Imitation.** Google's own set, drawn on its Material design guidelines from
  the older Material Icons; the README names no Apple model. It does hold
  icons named for Apple platforms and devices, which are not to be taken (see
  above).
- **Upkeep and use.** 54,555 stars. Updated about weekly (commits of
  2026-08-28 to 2026-10-23, the newest two months old). Google takes no
  outside drawings. It ships no third-party logos.
- **Weights and filled forms.** Axes of the variable font: weight 100 to 700,
  fill 0 to 1, grade -50 to 200, optical size 20 to 48. The static files have
  weights 100 to 700 in steps of 100, fill 0 and 1, three grades, four sizes.
- **Form.** 4,304 names in the Rounded font's list, 4,157 directories under
  `symbols/web/`. Static SVG, one file for each name, style and setting. The
  variable fonts are TrueType with `glyf` and `gvar` tables (Rounded 15.2 MB,
  Outlined 10.7 MB).

### Tabler Icons (tabler/tabler-icons)

- **Release.** `v3.61.0`, commit `6fb72a4b8e5a3d88b3451520459c97d5e1649379`.
- **License.** `LICENSE` is MIT (Paweł Kuna), covering the files under
  `icons/`. The set holds brand logos (395 `brand-*` outline files, Apple's
  and Safari's among them). The marks are their owners' and these files would
  never be taken.
- **Imitation.** None found: its own 24-unit grid and 2-unit stroke; no mention
  of Apple's symbols in its README or contributing guide.
- **Upkeep and use.** 23,103 stars; release of 2026-12-21.
- **Weights and filled forms.** One drawn weight; other widths by changing the
  stroke width, which the README supports. 1,373 filled forms for 5,654
  outline icons.
- **Form.** SVG: outlines are stroked paths (round caps and joins), filled
  forms filled paths.

### Phosphor (phosphor-icons/core)

- **Release.** `v2.0.8`, commit `d42782b2abe747d904b971ccab48b182a1455f86`.
- **License.** `LICENSE` is MIT (Phosphor Icons), covering `assets/`.
- **Imitation.** None found: its own 256-unit grid; no mention of Apple's
  symbols in its README.
- **Upkeep and use.** 434 stars for this repository, 7,981 for
  `phosphor-icons/homepage`. Release of 2024-02-01, last push 2026-01-06: the
  least upkeep of the four.
- **Weights and filled forms.** Thin, light, regular and bold, a fill and a
  duotone form, each of all 1,248 icons.
- **Form.** SVG with filled paths in `assets/` (a few `rect` and `circle`
  elements in the fill forms).

### Lucide (lucide-icons/lucide)

- **Release.** `1.95.0`, commit `b13ca521ef61ef05e1ec08b9535d45e082168c6d`.
- **License.** `LICENSE` is ISC (Lucide Icons and contributors), and MIT (Cole
  Bemis) for the icons it lists as derived from Feather. Both texts would
  travel with the files.
- **Imitation.** None found: a fork of Feather; no mention of Apple's symbols
  in its README or contributing guide. It accepts no brand logos.
- **Upkeep and use.** 26,687 stars; release of 2026-12-22.
- **Weights and filled forms.** One drawn weight, others by stroke width; no
  filled forms.
- **Form.** 2,204 SVG files of stroked `path`, `circle`, `rect`, `line`,
  `ellipse` and `polyline` elements.

What was checked about imitation: the README files, and for Lucide and Tabler
their contributing guides and documentation, searched for Apple's symbols by
name, and the sets' lists of icon names. None of the text says that the set
follows Apple's icons or that it does not. No set's drawings were compared with
Apple's.

## Reading each set without network

Each repository holds its SVG files at the commit named, so a vendored copy of
any set needs no network. The clones of Tabler Icons, Phosphor and Lucide hold
no font file, so for them the route is SVG; a font that their packages build or
another repository publishes was not looked at.

| Set | A reader has to take | Stroking | Files read, size |
|---|---|---|---|
| Material Symbols | `path`; lines and quadratic curves; a view box or width and height | none | 1,218 for 87 icons, 873 KB (below) |
| Phosphor | `path`, a few `rect`, `circle`, `polygon` and `g`; lines, quadratic and cubic curves, elliptical arcs; `opacity` (duotone) | none | 7,488 in six forms, 3.8 MB |
| Tabler Icons | `path`; lines, quadratic and cubic curves, elliptical arcs; `fill`, `stroke` and `opacity` on single paths | outlines: width 2, round caps and joins; filled forms none | 5,654 outline, 3.3 MB; 1,373 filled, 0.8 MB |
| Lucide | `path`, `rect`, `circle`, `line`, `ellipse`, `polyline`; lines, quadratic and cubic curves, elliptical arcs; `fill` on some circles | all: width 2, round caps and joins | 2,204, 0.9 MB |

Every one needs an SVG reader for its row, a library or Nashi's own; this
trial compared no library. For the stroked sets the stroking itself exists:
`CGPath.copy(strokingWithWidth:lineCap:lineJoin:miterLimit:transform:)` in
`Sources/CoreGraphics` takes round caps and joins. Whether its outline renders
these icons as their authors' SVG renderers do was not tried.

## Reading the recommended set

All files are in the repository at the pinned commit, so a vendored copy needs
no network. Two routes:

- **Static SVG files** (for `harness/icon-set`, which limits `ThirdParty/` to
  the icons the table names). Per icon, the 24 px files of grade 0 are 14: seven
  weights, unfilled and filled. The 1,218 such files of the 87 icons the table
  below uses are 873 KB. Each is one `path`; the path commands met were `M`,
  `L`, `H`, `V`, `Q`, `T`, `Z` and their relative forms, all filled, with no
  stroke to expand. All have the view box `0 -960 960 960` except the 14 of
  `auto_awesome`, which give a width and height of 24 and no view box, so a
  reader has to take both. Reading them needs a small SVG path reader, a
  library or Nashi's own; this trial compared none.
- **The variable font**, unmodified and whole, through FreeType, which Nashi
  already uses (ADR-0253). It needs no new parser and gives every weight from
  100 to 700, at the cost of 15 MB. Not tried here: that FreeType gives the
  outline of a chosen weight and fill as the static file has it.

The first route fits the plan of `harness/icon-set`. That item decides how the
weights of Apple's symbols go to the seven of the set.

## The recommended set, name by name

"Uses" is the count over the 20 apps. FILL is the filled form (the files with
`fill1`). The names are those of the set's own list.

| # | Apple's name | Uses | Material Symbols name | FILL | Match |
|---:|---|---:|---|:--:|---|
| 1 | `xmark` | 112 | `close` | 0 | yes |
| 2 | `checkmark` | 92 | `check` | 0 | yes |
| 3 | `trash` | 42 | `delete` | 0 | yes |
| 4 | `plus` | 39 | `add` | 0 | yes |
| 5 | `square.and.arrow.up` | 35 | `share` | 0 | near |
| 6 | `ellipsis` | 33 | `more_horiz` | 0 | yes |
| 7 | `chevron.right` | 30 | `chevron_right` | 0 | yes |
| 8 | `checkmark.circle.fill` | 27 | `check_circle` | 1 | yes |
| 9 | `chevron.forward` | 22 | `chevron_forward` | 0 | yes |
| 10 | `pencil` | 21 | `edit` | 0 | yes |
| 11 | `info.circle` | 19 | `info` | 0 | yes |
| 12 | `safari` | 18 | `explore` | 0 | yes |
| 13 | `arrow.clockwise` | 16 | `refresh` | 0 | yes |
| 14 | `chevron.down` | 15 | `keyboard_arrow_down` | 0 | yes |
| 15 | `doc.on.doc` | 14 | `content_copy` | 0 | yes |
| 16 | `exclamationmark.triangle.fill` | 14 | `warning` | 1 | yes |
| 17 | `magnifyingglass` | 13 | `search` | 0 | yes |
| 18 | `camera` | 12 | `photo_camera` | 0 | yes |
| 19 | `link` | 12 | `link` | 0 | yes |
| 20 | `arrow.2.squarepath` | 11 | `repeat` | 0 | yes |
| 21 | `at` | 11 | `alternate_email` | 0 | yes |
| 22 | `checkmark.circle` | 11 | `check_circle` | 0 | yes |
| 23 | `exclamationmark.triangle` | 11 | `warning` | 0 | yes |
| 24 | `person.crop.circle` | 11 | `account_circle` | 0 | yes |
| 25 | `plus.circle.fill` | 11 | `add_circle` | 1 | yes |
| 26 | `sparkles` | 11 | `auto_awesome` | 0 | yes |
| 27 | `star.fill` | 11 | `star` | 1 | yes |
| 28 | `calendar` | 10 | `calendar_today` | 0 | yes |
| 29 | `chevron.backward` | 10 | `chevron_backward` | 0 | yes |
| 30 | `list.bullet` | 10 | `format_list_bulleted` | 0 | yes |
| 31 | `minus.circle.fill` | 10 | `do_not_disturb_on` | 1 | yes |
| 32 | `play.fill` | 10 | `play_arrow` | 1 | yes |
| 33 | `xmark.circle.fill` | 10 | `cancel` | 1 | yes |
| 34 | `chevron.left` | 9 | `chevron_left` | 0 | yes |
| 35 | `clock` | 9 | `schedule` | 0 | yes |
| 36 | `folder` | 9 | `folder` | 0 | yes |
| 37 | `gearshape` | 9 | `settings` | 0 | yes |
| 38 | `photo` | 9 | `image` | 0 | yes |
| 39 | `photo.on.rectangle.angled` | 9 | `photo_library` | 0 | yes |
| 40 | `questionmark.circle` | 9 | `help` | 0 | yes |
| 41 | `arrow.up` | 8 | `arrow_upward` | 0 | yes |
| 42 | `arrow.up.arrow.down` | 8 | `swap_vert` | 0 | yes |
| 43 | `chevron.up.chevron.down` | 8 | `unfold_more` | 0 | yes |
| 44 | `doc` | 8 | `draft` | 0 | yes |
| 45 | `eye` | 8 | `visibility` | 0 | yes |
| 46 | `gear` | 8 | `settings` | 0 | near |
| 47 | `globe` | 8 | `language` | 0 | yes |
| 48 | `line.3.horizontal.decrease.circle` | 8 | `filter_list` | 0 | near |
| 49 | `lock` | 8 | `lock` | 0 | yes |
| 50 | `lock.fill` | 8 | `lock` | 1 | yes |
| 51 | `star` | 8 | `star` | 0 | yes |
| 52 | `waveform` | 8 | `graphic_eq` | 0 | yes |
| 53 | `circle` | 7 | `circle` | 0 | yes |
| 54 | `heart.fill` | 7 | `favorite` | 1 | yes |
| 55 | `person.badge.plus` | 7 | `person_add` | 0 | yes |
| 56 | `quote.opening` | 7 | `format_quote` | 0 | near |
| 57 | `server.rack` | 7 | `dns` | 0 | yes |
| 58 | `tray` | 7 | `inbox` | 0 | yes |
| 59 | `xmark.circle` | 7 | `cancel` | 0 | yes |
| 60 | `arrow.down.circle` | 6 | `arrow_circle_down` | 0 | yes |
| 61 | `arrowshape.up.circle` | 6 | `arrow_circle_up` | 0 | near |
| 62 | `arrow.uturn.down` | 6 | `u_turn_left` | 0 | yes |
| 63 | `bird` | 6 | `raven` | 0 | yes |
| 64 | `checkmark.seal.fill` | 6 | `verified` | 1 | yes |
| 65 | `eye.slash` | 6 | `visibility_off` | 0 | yes |
| 66 | `gearshape.arrow.triangle.2.circlepath` | 6 | `published_with_changes` | 0 | near |
| 67 | `number` | 6 | `tag` | 0 | yes |
| 68 | `speaker.slash` | 6 | `volume_off` | 0 | yes |
| 69 | `square.grid.2x2` | 6 | `grid_view` | 0 | yes |
| 70 | `trash.fill` | 6 | `delete` | 1 | yes |
| 71 | `arrow.forward` | 5 | `arrow_forward` | 0 | yes |
| 72 | `arrowshape.turn.up.left` | 5 | `reply` | 0 | yes |
| 73 | `box.truck` | 5 | `local_shipping` | 0 | yes |
| 74 | `chart.bar` | 5 | `bar_chart` | 0 | yes |
| 75 | `circle.fill` | 5 | `circle` | 1 | yes |
| 76 | `clock.arrow.circlepath` | 5 | `history` | 0 | yes |
| 77 | `ellipsis.circle` | 5 | `pending` | 0 | yes |
| 78 | `exclamationmark.circle` | 5 | `error` | 0 | yes |
| 79 | `folder.fill` | 5 | `folder` | 1 | yes |
| 80 | `fork.knife` | 5 | `restaurant` | 0 | yes |
| 81 | `iphone` | 5 | `smartphone` | 0 | yes |
| 82 | `network.badge.shield.half.filled` | 5 | `vpn_lock` | 0 | yes |
| 83 | `paintpalette` | 5 | `palette` | 0 | yes |
| 84 | `person.badge.key.fill` | 5 | `passkey` | 1 | yes |
| 85 | `person.badge.minus` | 5 | `person_remove` | 0 | yes |
| 86 | `person.fill.badge.plus` | 5 | `person_add` | 1 | yes |
| 87 | `questionmark` | 5 | `question_mark` | 0 | yes |
| 88 | `repeat` | 5 | `repeat` | 0 | yes |
| 89 | `xmark.icloud.fill` | 5 | `cloud_off` | 0 | near |
| 90 | `applewatch.radiowaves.left.and.right` | 4 | `watch_vibration` | 0 | yes |
| 91 | `bell.fill` | 4 | `notifications` | 1 | yes |
| 92 | `bird.fill` | 4 | `raven` | 1 | yes |
| 93 | `doc.on.clipboard` | 4 | `content_paste` | 0 | yes |
| 94 | `doc.richtext` | 4 | `article` | 0 | near |
| 95 | `doc.text` | 4 | `description` | 0 | yes |
| 96 | `exclamationmark.bubble` | 4 | `feedback` | 0 | yes |
| 97 | `heart` | 4 | `favorite` | 0 | yes |
| 98 | `livephoto` | 4 | `motion_photos_on` | 0 | near |
| 99 | `message` | 4 | `chat_bubble` | 0 | yes |
| 100 | `mic.fill` | 4 | `mic` | 1 | yes |

The "near" rows: `gear` gets the same icon as `gearshape`, though Apple names two;
`line.3.horizontal.decrease.circle` has no circle; `quote.opening` shows marks
of the closing shape (mirroring is allowed, rotating is not);
`arrowshape.up.circle` has a line arrow, not a solid-shaped one;
`gearshape.arrow.triangle.2.circlepath` has no gear; `xmark.icloud.fill` has a
struck-through cloud, not a cross on it; `doc.richtext` shows text lines only;
`livephoto` shows one broken ring and a dot; `square.and.arrow.up` is three
joined dots, with no square or arrow.

## Not verified

- That the icons look like Apple's in a side by side comparison: none was made.
- That the Feather list in Lucide's license, or any set's contributor
  drawings, are free of copied work: the licenses are taken as stated.
- Coverage of the names after the first 100.
