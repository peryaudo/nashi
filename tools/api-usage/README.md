# tools/api-usage

Tallies what the 20 target apps (PROMPT.md §9.2) use of the frameworks: imports, type references,
member references, and per app the counts of `@objc`, `#selector`, `#if os(iOS)`, and Objective-C
sources. The tally is `docs/api-usage.md` (PROMPT.md §9.1 M1); it orders the work of M2 to M5.

    tools/api-usage/run                              write docs/api-usage.md from apps/
    tools/api-usage/run --check docs/api-usage.md    what `make check` runs
    tools/api-usage/run --json <file>                every count, not only the most referenced
    tools/api-usage/run --help

`run` builds the tool through `harness/build-request` and starts it. Run `tools/clone-apps --verify`
first: this tool reads the clones as they are and does not ask git whether they are at their pins.

## Inputs

- `apps/PINS.json`, in the format the docstring of `tools/clone-apps` states (schema 1). Every app
  with status `pinned` is tallied; an app with status `removed` is named under the table and not
  tallied; an `unpinned` app, another schema, a name outside `[A-Za-z0-9._-]`, or two names that
  differ only in case stop the run.
- `apps/<name>/src` for every pinned app: a directory, not a link to one. A pinned app without it
  stops the run, and so does a directory under `apps/` that the pins do not name.

Below `src`, every regular file is taken by its suffix, whatever its case: `.swift` is parsed,
`.m` and `.mm` count as Objective-C sources, `.h` as headers, anything else is passed over. Hidden
directories are read like any other, except `.git`. A symbolic link is counted and never followed.
A FIFO, socket, or device stops the run. A Swift file that is not UTF-8 or that the parser reports
syntax errors in is listed under "Swift files not tallied" and on standard error, and contributes
nothing. Tests, samples, and vendored sources inside a clone are tallied like the app's own.

## What is counted

The Swift files are parsed with swift-syntax (the toolchain's own copy, ADR-0019); nothing is found
by searching text, so comments and string literals contribute nothing. The tool does not resolve
names, so every count is a count of what is written:

- Every branch of every `#if` is read, whichever would be compiled.
- **Imports:** one per `import` declaration, under the first component of its path
  (`import struct Foundation.Date` counts for `Foundation`).
- **`@objc`:** attributes named `objc`, with or without a selector. `@objcMembers` has its own column.
- **`#selector`:** `#selector(...)` expressions.
- **`#if os(iOS)`:** `#if` and `#elseif` clauses whose condition contains `os(iOS)` anywhere,
  negated or combined. `#if canImport(UIKit)` is counted the same way in its own column.
- **Type references:** a name in type position, an attribute with a capitalized name, and a
  capitalized name in an expression (`UIColor` in `UIColor.red`), with its dotted path when it
  has one (`UIView.AutoresizingMask`). A capitalized function (`NSLocalizedString`) is therefore
  listed as a type. Generic parameters are not counted.
- **Member references:** `Type.member` when the member is written after a capitalized path, and
  `.member` when it is written after a value or as an implicit member, because the type of the
  value is unknown. A call adds its argument labels (`.insertSubview(_:at:)`); trailing closures
  are not in the list, so `xs.map { }` is `.map()`. A call of a capitalized name is its
  initializer (`UIView.init(frame:)`). Key-path components count as `.member`.
- **An app's own declarations:** a reference whose first name is a type the app declares at the
  top level of any of its files, or a type nested in a type that encloses the reference, is left
  out for that app. A type declared inside a body of code (a function, a closure, an accessor, a
  `case`), inside such a local type, or inside an extension of a type that has no dotted name
  (`extension [Int]`) hides its name only for the references within that body or extension; the
  same name anywhere else in the app is counted. Members cannot be attributed, so `.member` rows are kept, and the last column
  of the member table says how many apps declare a member of that name themselves (overrides do
  not count as declaring).

The tables are ordered by reference count, then by name. The Markdown shows the `--top` most
referenced types and members (default 300); `--json` holds all of them per app.

## JSON (version 1)

    {"version": 1, "removed": [<name>...], "apps": [<app>...]}

Each app: `name`, `commit`, `swiftFiles`, `untallied` (`[{"path", "reason"}]`), `objcSources`,
`headers`, `symlinks`, `objcAttributes`, `objcMembersAttributes`, `selectors`, `ifOSiOS`,
`ifCanImportUIKit`, and the maps from name to count `imports`, `types`, `members`, and the sorted
list `declaredMembers`. The version rises with every incompatible change.

## `--check`

Compares a file with the pins and then with the tally, and writes nothing. The Apps table of the
file must list exactly the pinned apps and their commits. Where no pinned app has anything at
`apps/<name>/src` (the root worktree, where the clones are not kept) only that is compared, and
the output says that the counts were not compared. Where some clones are present and others are
not, the check fails as any run does.

## Exit status

0 written, or equal under `--check`; 1 `--check` found a difference; 2 wrong command line; 5 an
input or output could not be used (named on standard error), or the build of the tool failed.
