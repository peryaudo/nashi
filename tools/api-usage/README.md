# tools/api-usage

Tallies what the public target apps (PROMPT.md §9.2) use of the frameworks: imports, type references,
member references, and per app the counts of `@objc`, `#selector`, `#if os(iOS)`, and Objective-C
sources. The tally is `docs/api-usage.md` (PROMPT.md §9.1 M1); it orders the work of M2 to M5.

    tools/api-usage/run                              write docs/api-usage.md from apps/
    tools/api-usage/run --check docs/api-usage.md    what `make check` runs
    tools/api-usage/run --json <file>                every count, not only the most referenced
    tools/api-usage/run --help

`run` builds the tool through `tools/build` and starts it. Run `tools/clone-apps --verify`
first: this tool reads the clones as they are and does not ask git whether they are at their pins.

## Inputs

- `apps/PINS.json`, in the format the docstring of `tools/clone-apps` states (schema 1). Every app
  with status `pinned` is tallied; an app with status `removed` is named under the table and not
  tallied; an `unpinned` app, another schema, a name outside `[A-Za-z0-9._-]`, or two names that
  differ only in case stop the run.
  An app marked `"private": true` is left out: it is not tallied, its clone is never read,
  present or not, and neither a report nor a failure names it (`docs/api-usage.md` has no row
  for it, and `--check` expects none). A `private` that is not `true` stops the run.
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

- A `.git` entry and a directory named `.build`, at any depth, are not read: `.build` holds what
  `nashi build` or SwiftPM left in a clone, its `latest` link among it. A link or file of that name
  is counted as any other.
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
not, the program fails as any run does; `tools/api-usage/run --check <file>` therefore tallies the
clones of the main checkout when the worktree it runs in has only some of them.

## Exit status

0 written, or equal under `--check`; 1 `--check` found a difference; 2 wrong command line; 5 an
input or output could not be used (named on standard error), or the build of the tool failed.

## Cumulative coverage (ADR-0131 and ADR-0142)

    tools/api-usage/coverage Foundation tally.json
    tools/api-usage/coverage Foundation tally.json --json --complete

Pass the version 1 file written by `run --json`. The command adds the `types` and `members`
counts across all apps by name within each map. A row belongs to the module when its first component is a
documented top-level class, struct, enum, protocol, type alias, or global function. The module's
API docs supply this index, including the Foundation TypeIndex entries. Members of types the
module only extends do not establish ownership. The report gives the total count of
receiver-less member rows (names starting with a dot) separately from the module's attributed
count.

Rows are sorted by descending count and then ascending name. If both maps have a row of the
same name and count, the member row comes first. The report takes the shortest
prefix whose cumulative count reaches at least 95% of the module's attributed count. It reports
every row in that prefix and the gaps for each unimplemented row. A bare global function name
such as `NSLocalizedString` checks all documented signatures of that function. The same rule
applies to initializer-shaped member rows such as `NSLocalizedString.init(_:comment:)` when
there is no exact API entry for the row. For other initializer and method calls without an
exact entry, coverage checks documented signatures of the same qualified name that contain every
written argument label in order. This accommodates omitted default arguments and trailing
closures. The tally does not resolve overloads or establish which parameters can be omitted, so
coverage checks every candidate. Other names are checked as written.

Rows with only explicitly unavailable iOS entries or entries introduced after the pinned iOS
version in `oracle/ORACLE_ENV.json`, member rows without a matching entry whose receiver type
has only such entries, and member rows of aliases to types
outside the module are excluded before the prefix is computed. The API-docs type index resolves alias
targets. The tool uses the SwiftSyntax-backed tally executable to parse type alias declarations.
The version comparison and pin validation follow the docstring of `tools/api-coverage`.
Missing iOS availability is treated as unspecified. When every iOS-available entry is deprecated,
the row is judged by those entries. A member without a matching entry follows the verdict of its
receiver type when the type's applicable entries are in listed areas and none has
`membersTranscribed: false`. Otherwise it is unimplemented with no area.

Every applicable entry for the row must be outside `<Module>/TypeIndex` and in an area listed in
`conformance/TARGET_AREAS.txt`, have a public compile probe that passes on Linux, and have no
unimplemented trap naming the entry. A passing TypeIndex compile probe cannot establish
implementation even when the area is listed. The entry, verdict, and trap rules are those of
`tools/api-coverage`. Unrelated traps and the number of behavioral probes do not enter this
condition. Use `--root <tree>` to read another checkout and `--verdicts <file>` to use the public
verdicts from `tools/conform --json` in place of the tree's public passing list. The command only
reads its inputs and discovers public probes.

The version 1 JSON report has `module`, `verdicts` (the verdict source), `total`,
`unattributed`, `top95` (ordered `{name, count, kind}` rows, where `kind` is `types` or `members`), `top95Count` (their summed count),
`unimplemented` (rows with a `gaps` array of `{area, reason}` objects), and `complete`
(whether there are zero unimplemented rows in the prefix). A gap with no known area uses null.
`rowClasses` reports `unavailable`, `laterThanOracle` (excluded rows with at least one
later candidate and no candidate available at the pin), `foreignAliasMembers`, `deprecatedOnly`, `typeFallback`, and
`noMemberEntry` across the whole tally for the module. Each class has ordered `rows` and a `total`
of their reference counts. The text report lists each populated class with its rows and total.

The internal `run --alias-targets` exchange reads a JSON array of declaration strings on stdin
and writes a parallel JSON array of target identifier paths on stdout. A non-named target has
an empty path. This exchange and the coverage report use version 1 of the row classification
format described here.

Exit status is 0 for a report, or 1 with `--complete` when a prefix row is unimplemented.
A wrong command line exits 2, an unusable input exits 3, and a report that cannot be written
exits 4. Run the CLI tests with `python3 -B tools/api-usage/Tests/test_coverage.py`.

## Nightly Markdown report

    tools/api-usage/report tally.json

Writes `docs/api-coverage.md` atomically using the same version 1 tally and cumulative
coverage rules above. For every module in `conformance/TARGET_AREAS.txt` or its
mapped API inventory areas (such as CoreGraphics for the Foundation/CGFloat probes), it
reports the implemented share of both the rows and the reference counts in the 95%
prefix, and every unimplemented row with its count and all causes. A module without
attributed references has an undefined share (N/A). `--root <tree>` selects another
checkout, including the destination. A failure leaves any earlier report intact.

The nightly clones and verifies the pinned apps in its measured worktree, generates
the full tally after recording the public passing list, and installs the generated
report alongside the nightly record. The temporary tally is discarded. The report
records the measured commit's coverage and is refreshed by the next nightly or
scoped confirmation. A report generation failure is diagnosed on standard error and
leaves the earlier report in place (or absent on the first run). The probe record,
regression backlog entry and clean-run tag are installed as usual.

## First app inventory

    tools/api-usage/first-app
    tools/api-usage/first-app --app <package-directory> --packages <dependency-checkouts> --root <tree>

Writes `docs/first-app.md` atomically. The default app is
`apps/clean-architecture-swiftui/src`; its production package targets and the products
of direct package dependencies of all app targets are selected from `swift package dump-package`.
`swift package describe --type json` supplies the selected source files.
The dependency checkout directory defaults to `apps/clean-architecture-swiftui/packages`,
with one subdirectory per dependency name, using the lowercase checkout names
from `tools/clone-apps`. Explicitly supplied checkouts may also use the manifest's
package spelling. Run against the desired pinned checkouts;
the tool records their current Git revisions, and does not fetch or resolve packages.
Test target sources are outside this report, but pinned library products used by app tests
are included. The executable `swift-decls` must already be built.

The internal `run --source-tallies <source-directory> [<relative-source>...]` command writes the version 1
JSON above, one `apps` entry per Swift file named by its relative path. It resolves
app-owned type names across that target, includes macro and free function spellings,
and fails if there are no Swift files or if sources cannot be tallied. It retains
per-file imports and adds qualified member and free function declaration spellings to
`declaredMembers` for the first-app report. `propertyTypes` maps
qualified app property names to their written type or initializer origin spellings
(as sorted arrays of distinct strings);
ordinary whole-app tallies retain their original JSON fields. In this source-only mode, a member key
`Root..member(labels:)` retains a written receiver root separately from an ordinary
static path `Root.member(labels:)`. The root comes from a lexical type annotation, cast, conditional binding,
app property declaration, or an implicit member's written type context. A written
generic specialization is retained as `Root<>` in receiver and property-type keys,
including array and dictionary syntax.
It keeps same-spelled app members ambiguous unless evidence identifies the member
on the receiver itself, since the specialization may supply a wrapped-value member. A bare
call in an extension is an intermediate-origin candidate until matching member
evidence establishes its receiver. An unbound bare property used as a receiver
in an external extension retains that extension type as its chain origin.
An app type with a single written external base or conformance can contribute that
base as a receiver root. `Root.property.chain...member(labels:)` retains all written intermediate property
names. An intervening call or inferred result with no written type is represented
by `<result>` rather than dropped. The report follows a chain only when each result is established by an
exact documented property result or a written app property type. An incomplete
chain requires matching member evidence before contributing module counts. `Root....member(labels:)` retains a
constructor origin. For an already inventoried type, member evidence is required
before assigning it to the module, since an initializer may be failable. A type
with an explicit module qualifier or an oracle ownership witness can still supply
a constructor candidate.
This is source evidence for module attribution; intermediate
calls may return a different type. The report retains the root in the candidate column. Unbound bare value receivers
are also recorded, and appear in the framework report when an inventory match or
compile witness supplies ownership evidence. A key `@Attribute.property` or
`@Attribute.property..member(labels:)` preserves a bare receiver rooted in an
unbound property of an app type with a single written attribute, including in
extensions elsewhere in the target. The report uses this attribute context only
when the qualified property itself has a public oracle witness.

The report lists references after excluding syntactically identified app declarations,
including qualified extension members and bare calls through lexical parameters or locals.
It matches documented names, including argument labels using the cumulative coverage rules
above. Receiver-less calls with a unique module among matching inventory entries
can supply an inventory receiver candidate when the app has no matching declaration
and no directly written receiver contradicts that module. Receiver-less properties,
initializers and implicit members without a type context still require a witness or
receiver evidence. Source-only implicit member keys with no written type context
carry `!` before the member to preserve that distinction. An assignment's implicit
member key carries `=` and retains the assigned property's full chain. Its final
written or documented property type supplies the expected type, with an optional
wrapper removed. A leading-underscore property matching a declared property with a single
type-shaped attribute supplies that attribute as a candidate backing-storage type.
The backing-storage name itself belongs to the app. An unresolved assigned type
cannot supply a module candidate.
A single-argument method context carries `^` and its written call spelling; agreeing
documented parameter types can establish the expected type. A typed oracle witness can
also use the exact contextual key (for example, `^method(_:)..member` with symbol
`ArgumentType.member`). Bare nonlocal property references inside extensions carry
`~` and the extended type. Direct member evidence is required for a module row;
when a framework extension is known but the member has no evidence, the reference
remains in Unresolved. Lexical bindings and declared app members are excluded.
Written method result
paths retain the call spelling, including argument labels. Source-declared method
results share the `propertyTypes` mapping with written property types. Documented
simple method result types and inventoried conformances can establish the receiver
of a subsequent call. The source tally retains a written typealias target in
`propertyTypes` under the alias's name followed by `.<alias>`. Alias constructors
and direct member roots resolve through that target unless the app declares the
member on the alias. The resolver retains written Array and Set element types in
angle brackets and follows documented collection property types to the element
for `first`, `first(where:)`, and the latter's predicate argument. The collector
also retains the element path for `sorted(by:)` and `forEach` closure parameters.
A constructor closure argument records the call path followed by
`.<closureN:M>`, where N is the zero-based written argument position and M is the
zero-based closure parameter position. A nested constructor with a written
matching type annotation in its outer type's extension retains the qualified type.
An attribute argument
origin carries `&` followed by the attribute name. A directly returned implicit
member uses the declared function result, including `Self` in an extension.
Multiple candidate modules
remain ambiguous. A directly
typed receiver disambiguates app declarations on other types; app declarations on
the written receiver and unresolved intermediate results retain their ambiguity. A shared
import does not establish ownership, since modules can re-export names. A missing inventory
entry can still be attributed using an explicit module qualifier, an inventoried receiver type,
or an ownership note in `docs/first-app-ownership.json`. The latter is version 2, an object
with `version`, `groups` and `aliases`. Each group has `module`, `basis` (`documented` or `planned`),
`source` (citation), `roots` (unqualified type or function names) and `members` (receiver-less
member stems). Documented notes cite existing official-documentation summaries. Planned notes
cite the project scope and are provisional leads for the subsequent official-documentation
inventory work. A documented member note may establish a candidate through a
re-export even when its module is not directly imported, provided the written
receiver does not contradict it. The report marks their provenance explicitly and tallies planned ownership
rows separately in the module summary. `aliases` entries identify a documented type alias
(`module`, `name`) and its defining type (`targetModule`, `target`) with a `source` citation.
When both are inventory candidates for an unqualified type reference, the defining type gets
the row and the alias evidence is retained. A qualified alias reference keeps its module.
`no` describes the absence of target declaration evidence; a host-only pass without source
or target proof yields `unknown`. A failed current target witness leaves the declaration
unestablished even if a host witness passes. Mixed compile verdicts list each probe's result.
`docs/first-app-compile-probes.json` (version 2, `entries` array) maps each public compile
witness to its `probe` ID, syntactic `reference` spelling and `symbol` spelling on the
observed receiver. An optional `targetProbe` names a current public target witness whose
source also uses that reference; its passing verdict supplies declaration evidence, independently
of the mapped compile probe's verdict. An optional `related` array of `{reference, symbol}` objects records additional
contextual references explicitly compiled by the same probe. The references within
an entry are distinct, and a primary `targetProbe` is not copied to related
references. An optional `resultType` on a primary or related entry records the
explicit type established by that probe's typed public reference. This can supply
a property or factory result or the written constructor closure parameter path.
The report follows a result only when all entries for that path agree.
Entries are unique by probe ID, and every public `FirstAppInventory`
probe whose name starts with `compile_ownership_` needs a mapping. The report validates the current
public oracle golden and requires a single boolean `compiles = true` record. Missing,
stale or invalid goldens fail report generation. Type and macro entries supply ownership
for their exact names; member entries witness only the receiver and call form recorded.
A bare member with a witness is shown as a receiver candidate, not a resolved overload.
The Linux passing list independently determines whether the mapped compile probe passes.
To incorporate current filtered Linux verdicts, pass `--verdicts <file>` for each public
`tools/conform --filter <Module>/<Area> --json` result. The tool overlays these results on
the recorded list without modifying it. The report names the covered areas. Distinct files
must not overlap, and no verdict for a non-public probe is accepted. The JSON
`target_areas` identifies actual target verdicts, checked against `TARGET_AREAS.txt`.
For recorded verdicts the configured target areas supply that distinction.
See `docs/spec/first-app-ownership.md` for the oracle observations. Missing member entries of known receivers inherit the
receiver's ownership for planning; extensions may need further review. References without
unique ownership evidence appear once under Unresolved, with candidate inventory names,
imports, and matching app member spellings where available. Unresolved references are
excluded from framework counts. SwiftSyntax cannot determine receiver types,
resolve overloads, or discover the exports of frameworks whose inventory is absent. Some
local members and standard-library references can occur among unresolved rows.
`swift-decls` supplies public source declaration names, including inactive branches, using the
[version 6 declaration report](../swift-decls/README.md).
A passing public compile probe from a listed target area is target evidence,
including TypeIndex compile probes. A host pass is reported independently. `some` means only some matching entries qualify;
`no entry` means there is no compile probe specified. Missing inventories are expected
for modules still awaiting their first inventory items. Counts describe reference rows,
not distinct overloads.

Each reference row names the contributing source files and their counts. The trap column
reports every candidate symbol: yes if all matching source declarations have a direct
`nashiUnimplemented` body, some if only some do, no if none do, and unknown if no source
declaration matches or there is no named candidate. Any trapping accessor counts.
Public declarations are scanned across all Sources modules. A member of an external
receiver is matched by its written symbol name, including module-qualified extensions;
members of locally declared types in unrelated modules are excluded. Where the receiver
has no matching declaration, its source-declared superclass chain supplies inherited
members. Initializer inheritance requires additional evidence. A witness call spelling
omitting a label can resolve to the full inventory name when the entry links the same
compile witness and contains the written labels in order. Unresolved rows
report the status of each named candidate with its candidate module. The closing table
lists distinct candidate symbols with at least one trapping declaration, the source
modules declaring those bodies, and whether the reference is attributed or unresolved.
This is a source-body inventory, so compile witnesses alone cannot establish trap status.
