<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Measurement

Spec memo for the value type `Measurement<UnitType>` (PROMPT.md §7.6 step 2). Every statement is
an own-words summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do
not say; each such item names the probe that asks the oracle. Probe names are relative to
`conformance/probes/Foundation/Measurement/`.

## Sources

Fetched 2026-11-23 from developer.apple.com, one page at a time.

| Tag | Page |
|---|---|
| [M] | https://developer.apple.com/documentation/foundation/measurement |
| [init] | https://developer.apple.com/documentation/foundation/measurement/init(value:unit:) |
| [value] | https://developer.apple.com/documentation/foundation/measurement/value |
| [unit] | https://developer.apple.com/documentation/foundation/measurement/unit |
| [converted] | https://developer.apple.com/documentation/foundation/measurement/converted(to:) |
| [convert] | https://developer.apple.com/documentation/foundation/measurement/convert(to:) |
| [+U] | https://developer.apple.com/documentation/foundation/measurement/+(_:_:)-9lejn |
| [+D] | https://developer.apple.com/documentation/foundation/measurement/+(_:_:)-4fsbl |
| [-U] | https://developer.apple.com/documentation/foundation/measurement/-(_:_:)-2nnoy |
| [-D] | https://developer.apple.com/documentation/foundation/measurement/-(_:_:)-1a47h |
| [s*M] | https://developer.apple.com/documentation/foundation/measurement/*(_:_:)-1d26c |
| [M*s] | https://developer.apple.com/documentation/foundation/measurement/*(_:_:)-5tv8a |
| [M/s] | https://developer.apple.com/documentation/foundation/measurement/_(_:_:)-71kwk |
| [s/M] | https://developer.apple.com/documentation/foundation/measurement/_(_:_:)-98s40 |
| [<] | https://developer.apple.com/documentation/foundation/measurement/_(_:_:)-7pou4 |
| [==] | https://developer.apple.com/documentation/foundation/measurement/==(_:_:) |
| [Cmp] | https://developer.apple.com/documentation/foundation/measurement/comparable-implementations |
| [Eq] | https://developer.apple.com/documentation/foundation/measurement/equatable-implementations |
| [Dim] | https://developer.apple.com/documentation/foundation/dimension |
| [Unit] | https://developer.apple.com/documentation/foundation/unit |
| [UL] | https://developer.apple.com/documentation/foundation/unitlength |
| [UM] | https://developer.apple.com/documentation/foundation/unitmass |
| [UD] | https://developer.apple.com/documentation/foundation/unitduration |
| [UT] | https://developer.apple.com/documentation/foundation/unittemperature |
| [UC] | https://developer.apple.com/documentation/foundation/unitconverter |
| [UCL] | https://developer.apple.com/documentation/foundation/unitconverterlinear |
| [NSM] | https://developer.apple.com/documentation/foundation/nsmeasurement |

## Scope

In this area: the struct, its initializer, `value`, `unit`, `converted(to:)`, `convert(to:)`, the
eight arithmetic operators, `<`, `==`, and the conformances [M] lists that need nothing outside
the Swift standard library and Foundation's coders: `Comparable`, `Equatable`, `Hashable`,
`Encodable`, `Decodable`, `CustomStringConvertible`, `CustomDebugStringConvertible`,
`CustomReflectable`, `Sendable`, `ReferenceConvertible`. They are the first 26 entries of
`api-docs/Foundation.json` with `"area": "Foundation/Measurement"`.

The same area also lists, as kind `class` and by type only, the nine classes the probes take as
inputs: `Unit` [Unit], `Dimension` [Dim], `UnitLength` [UL], `UnitMass` [UM], `UnitDuration`
[UD], `UnitTemperature` [UT], `UnitConverter` [UC], `UnitConverterLinear` [UCL], and
`NSMeasurement` [NSM]. Each page gives the class declaration, the superclass (`NSObject` for
`Unit`, `UnitConverter`, and `NSMeasurement`; `Unit` for `Dimension`; `Dimension` for the four
`Unit*` classes; `UnitConverter` for `UnitConverterLinear`), and availability from iOS 10.0.
Each has a `compile_class_*` probe that names the type and its superclass. The oracle host
refuses a request while `api-docs` lists no class at all, because it takes the classes that have
a documentation page from there; that is why these entries are here before the classes' own
areas exist.

Not in this area, and absent from `api-docs` until their own areas add them:

- `formatted()`, `formatted(_:)`, `Measurement.FormatStyle`, `Measurement.AttributedStyle` [M]:
  locale-dependent formatting, an area of its own.
- `Specification`, `UnwrappedType`, `ValueType`, `defaultResolverSpecification` and the
  conformances `IntentValueConvertible`, `IntentValueExpressing`, `ElectricityInsightMeasure`
  [M]: they belong to AppIntents and EnergyKit.
- The members of `Unit`, `Dimension`, `UnitConverter`, `UnitConverterLinear`, the `Unit*`
  dimension classes, and `NSMeasurement`, and the `Unit*` classes no probe here uses: areas of
  their own. The probes here use them only as inputs (a few units of
  `UnitLength`, `UnitMass`, `UnitDuration`, `UnitTemperature`, `Unit(symbol:)`, and
  `UnitConverterLinear(coefficient:)`), so a difference in those classes shows up here too.
- `ReferenceConvertible` is only checked for the conformance and for `ReferenceType` being
  `NSMeasurement`; bridging with `as` needs the Objective-C layer (M4).
- `CustomReflectable`, `Hashable`, the two description protocols, and `Codable` have no member
  pages under [M]; only the conformance is documented. Their members are the requirements of
  those protocols, and all their behavior is "Unspecified" below.

## Documented behavior

Type [M]
- A measurement is a `Double` amount paired with a unit object; the generic parameter is the
  unit's class and must be `Unit` or a subclass.
- Available from iOS 10.0; nothing in the area is deprecated.
- The overview calls measurements immutable, while [value] declares `value` as `var` and
  [convert] is `mutating`. The declarations win for the API shape (`compile_value`,
  `compile_convert`); `unit` is a `let` [unit] (`compile_unit`).
- The operator set named by the overview is `+`, `-`, `*`, `/` and all comparison operators.

`init(value:unit:)` [init]
- Stores the amount and the unit it is given. No validation or conversion is described.

`value`, `unit` [value], [unit]
- The amount and the unit of the measurement, with no further statement.

`converted(to:)`, `convert(to:)` [converted], [convert], [Dim]
- Only where `UnitType` is a `Dimension`.
- `converted(to:)` gives a new measurement expressed in the other unit; `convert(to:)` does the
  same to the receiver in place. The other unit has to be of the same dimension.
- Every unit of a dimension carries a converter that expresses it in the dimension's base unit;
  the base unit's own coefficient is 1 [Dim]. A conversion therefore goes through the base unit.
- A unit made with `init(symbol:converter:)` on an existing dimension class takes part in
  conversion like the built-in ones [Dim].

`+`, `-` where `UnitType : Unit` [+U], [-U]
- Add or subtract two measurements. [-U] requires the two units to be equal in the sense of
  `isEqual` and gives the difference of the two amounts in the left operand's unit. [+U] states
  no requirement and no result unit.

`+`, `-` where `UnitType : Dimension` [+D], [-D]
- Add or subtract two measurements of one dimension. By [-D]: with the same unit the amounts are
  subtracted and the unit is kept; with different units both sides are converted to the
  dimension's base unit and the result is in the base unit. [+D] says only that it adds.

`*`, `/` with a scalar [s*M], [M*s], [M/s], [s/M]
- `Double * Measurement` and `Measurement * Double` multiply the amount and keep the unit.
- `Measurement / Double` divides the amount and keeps the unit.
- `Double / Measurement` gives the scalar divided by the amount, in the measurement's unit; the
  unit is not inverted.

`<` [<], [Cmp]
- Generic over two unit types, so the operands need not have the same `UnitType`.
- True when the two can be compared and the left amount is smaller than the right one after the
  right one has been converted. Which pairs cannot be compared is not said.

`==` [==], [Eq]
- Generic over two unit types.
- With equal units the amounts are compared. Otherwise the right side is converted to the left
  side's unit and the amounts are compared.

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it.

Initializer and properties
- Whether NaN, the infinities, and negative zero are stored as given: `init_nonfinite`,
  `init_negative_zero`, `value_set_nonfinite`.
- Whether `unit` is the very object passed in: `unit_same_instance`.
- Whether an empty symbol or a unit that is not a dimension is accepted: `unit_empty_symbol`,
  `init_custom_unit`.
- Whether assigning `value` on a copy leaves the original alone: `value_copy_independent`.

Conversion
- The result of converting to the unit the measurement already has (exact, or through the base
  unit and back): `converted_same_unit`, `convert_same_unit`.
- Whether a round trip through another unit returns the exact amount: `converted_round_trip`.
- Converters with a constant term (temperatures): `converted_temperature`.
- Non-finite amounts: `converted_nonfinite`.
- A target unit of another dimension, which the type system admits for
  `Measurement<Dimension>`: `converted_other_dimension`.
- Whether `convert(to:)` on a copy changes the original: `convert_copy_independent`.

Addition and subtraction
- [+U]: the result's unit, and whether two distinct unit objects with the same symbol count as
  equal units: `add_unit_basic`, `add_unit_equal_symbols`, `subtract_unit_equal_symbols`.
- [+D]: whether addition follows the rule [-D] states (same unit kept, otherwise base unit):
  `add_dimension_same_unit`, `add_dimension_mixed`, `add_dimension_mixed_nonbase`.
- Whether "the same unit" for the dimension overloads means the same object or `isEqual`:
  `add_dimension_equal_custom_units`.
- Mixed temperature units, where the base-unit rule gives a sum in kelvin:
  `add_dimension_temperature`, `subtract_dimension_temperature`.
- Overflow and infinity minus infinity: `add_unit_infinities`.
- The sign of a zero difference: `subtract_unit_self`.

Scalar operators
- Zero, negative, NaN, and infinite scalars; division by zero in both directions:
  `multiply_left_zero`, `multiply_left_nonfinite`, `multiply_right_nan`, `divide_by_zero`,
  `divide_scalar_by_zero_value`.
- Whether the two multiplication overloads give bit-identical amounts:
  `multiply_right_matches_left`.

Comparison
- How `<` treats different units of one dimension (the page says only that the right side is
  converted): `less_mixed_units`, `less_equal_values`, `less_sorted`, `less_min_max`.
- NaN on either side: `less_nan`, `equal_nan`.
- `>`, `<=`, `>=` and `!=`, which come from `Comparable` and `Equatable`:
  `less_derived_operators`, `equal_not_equal_operator`.
- `<` for units that are not dimensions: `less_non_dimension`.
- Whether `==` across units is exact or tolerant, and whether its result depends on which side
  is converted: `equal_mixed_units`, `equal_mixed_inexact`.
- `==` across two dimensions and across two plain units, where no conversion exists:
  `equal_different_dimensions`, `equal_non_dimension`.
- Negative zero: `equal_negative_zero`.

Descriptions and reflection (no member pages)
- The text of `description` and how the amount is written (fractions, exponents, NaN,
  infinity, negative zero, an empty or spaced symbol): `description_basic`,
  `description_value_forms`, `description_custom_symbol`, `description_interpolation`.
- Whether `debugDescription` differs from `description`: `debug_description_basic`,
  `debug_description_reflecting`, `debug_description_nonfinite`.
- The mirror's children, their labels and order, their values, and the display style:
  `mirror_child_labels`, `mirror_child_values`, `mirror_display_style`. For the `unit` child
  the probe records what kind of value it is (a string, a unit object, the very unit the
  measurement was built with) and its text or symbol, never a type name or an object
  description, which carry platform class names and addresses.

Hashing (no member pages)
- Whether measurements that compare equal hash alike, with the same unit, across units of one
  dimension, and for plain units with equal symbols: `hash_equal_same_unit`,
  `hash_equal_mixed_units`, `hash_non_dimension`, and through `Set` and `Dictionary`:
  `hash_set_dedup`, `hash_dictionary_key`. Only equality of hash values is recorded, never a
  hash value, which differs from run to run.

Coding (no member pages)
- The keys and nesting an encoder is given, for a dimension, a plain unit, and a converter with
  a constant: `encode_json_dimension`, `encode_json_unit`, `encode_json_temperature` (JSON with
  sorted keys, so the text is deterministic).
- What a decoder needs and which error a missing member gives: `decode_json_dimension`,
  `decode_json_unit`, `decode_missing_converter`, `decode_missing_value`.
- Whether a decoded measurement equals the encoded one and whether its unit equals the built-in
  unit: `decode_round_trip`, `decode_unit_equality`.
- Decoding the encoding of one dimension as a measurement of another:
  `decode_other_dimension_type`.

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), so these stay open; the
implementation may do whatever the documentation permits (PROMPT.md §3):

- `+` and `-` of the `Unit` overloads with units that are not equal ([-U] makes equality a
  requirement and names no outcome for breaking it).
- `<` for a pair that "cannot be compared" [<], such as two different plain units or two
  dimensions.
- Encoding a measurement whose unit has a converter that is not linear.

## Probes

147 probes: 117 public and 30 holdout (20.4%). Every symbol of the area has one compile probe
(`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under `compileProbe`) and at least
three behavior probes (normal, boundary, interaction); the holdout repeats every group with
other units and amounts. A compile probe records one value because a probe that records nothing
stops the run; `compile_unit` records that the key path to `unit` is not writable, which is how
a probe can tell `let` from `var`. `compile_less` and `compile_equal` bind the operators to a
function type with two different unit types, which only the two-parameter generic form accepts.

No probe depends on the locale, the time zone, the clock, or the file system.

## Declarations: none under `Sources/` yet

No file under `Sources/` declares this API, and this is deliberate, not an omission:

- Before M2, Nashi is built with the unmodified toolchain (PROMPT.md §6.3), where
  `import Foundation` is the toolchain's own Foundation (swift-corelibs-foundation, Apple's
  official OSS, PROMPT.md §2.2 item 8). It already declares `Measurement`, and `NashiRuntime`,
  ProbeKit, and every probe import it. `Package.swift` has no `Foundation` target, and this role
  may not edit `Package.swift`. A target of that name would, as far as the author can tell
  without trying it, take the place of the toolchain's module for every target of the package.
- A declaration of `Measurement` needs `Unit` and `Dimension`, which are Objective-C classes
  (`NSUnit`, `NSDimension`, deriving from `NSObject`), the scope of M4.
- A source file that no target compiles could not be checked by `harness/build-request`, and a
  stub that is not built gives app code neither a declaration nor a trap.

What was checked instead: `tools/conform --filter Foundation/Measurement --no-write` built all
117 public probes through the build daemon against the toolchain's Foundation and ran them; each
ended without a trap or a crash and is `NO_GOLDEN` until the oracle has run. The holdout probes
were not built on Linux by the author (`make conform HOLDOUT=1` is the fixer's).

Consequence for step 6 of §7.6: on Linux these probes currently judge the toolchain's
Foundation. Where a golden differs from it, the fix is a Nashi-owned `Measurement`, which needs
a decision on how a module named `Foundation` exists before M2 (an ADR and a change to
`Package.swift`, both the supervisor's); until then there is no file in this unit for an
implementer to change.
