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

The same area also holds the classes the probes take as inputs, now with the members the
target needs to build and run them (the item that implements this area, `Foundation/Measurement`
in BACKLOG.md): `Unit` [Unit], `Dimension` [Dim], `UnitLength` [UL], `UnitMass` [UM],
`UnitDuration` [UD], `UnitTemperature` [UT], `UnitConverter` [UC], `UnitConverterLinear`
[UCL], and `NSMeasurement` [NSM]. Each page gives the class declaration, the superclass
(`NSObject` for `Unit`, `UnitConverter`, and `NSMeasurement`; `Unit` for `Dimension`;
`Dimension` for the four `Unit*` classes; `UnitConverter` for `UnitConverterLinear`), and
availability from iOS 10.0. Each class has a `compile_class_*` probe that names the type and its
superclass. The members are listed under "The units" below; their compile probes, which
`api-docs` names under `compileProbe`, and their own behavior probes are specified under
"Members of the unit classes" at the end of this memo.

Eight more `Dimension` subclasses each supply one read-only class property
for [NSCoding Y10](NSCoding.md). The class and property entries in
`api-docs/Foundation.json` cite the Apple pages linked below. The class entries
belong to `Foundation/TypeIndex` (`"membersTranscribed": false`) and name that
area's compile probes; the property entries are this area's. The
`compile_class_unit<name>` probes here, named by no entry, and the
`compile_unit<name>_<member>` probes check the superclass and the property's
type. The Y10 archives give the Objective-C
names, symbols, linear converters and specifiers.

| Class | Property |
|---|---|
| [UnitAngle](https://developer.apple.com/documentation/foundation/unitangle) | [degrees](https://developer.apple.com/documentation/foundation/unitangle/degrees) |
| [UnitArea](https://developer.apple.com/documentation/foundation/unitarea) | [squareMeters](https://developer.apple.com/documentation/foundation/unitarea/squaremeters) |
| [UnitEnergy](https://developer.apple.com/documentation/foundation/unitenergy) | [joules](https://developer.apple.com/documentation/foundation/unitenergy/joules) |
| [UnitFrequency](https://developer.apple.com/documentation/foundation/unitfrequency) | [hertz](https://developer.apple.com/documentation/foundation/unitfrequency/hertz) |
| [UnitPower](https://developer.apple.com/documentation/foundation/unitpower) | [watts](https://developer.apple.com/documentation/foundation/unitpower/watts) |
| [UnitPressure](https://developer.apple.com/documentation/foundation/unitpressure) | [newtonsPerMetersSquared](https://developer.apple.com/documentation/foundation/unitpressure/newtonspermeterssquared) |
| [UnitSpeed](https://developer.apple.com/documentation/foundation/unitspeed) | [metersPerSecond](https://developer.apple.com/documentation/foundation/unitspeed/meterspersecond) |
| [UnitVolume](https://developer.apple.com/documentation/foundation/unitvolume) | [liters](https://developer.apple.com/documentation/foundation/unitvolume/liters) |

Not in this area, and absent from `api-docs` until their own areas add them:

- `formatted()`, `formatted(_:)`, `Measurement.FormatStyle`, `Measurement.AttributedStyle` [M]:
  locale-dependent formatting, an area of its own.
- `Specification`, `UnwrappedType`, `ValueType`, `defaultResolverSpecification` and the
  conformances `IntentValueConvertible`, `IntentValueExpressing`, `ElectricityInsightMeasure`
  [M]: they belong to AppIntents and EnergyKit.
- The remaining `Dimension` subclasses of [Dim] Table 1 and other properties of the eight classes above,
  `Dimension.init(forLocale:)` and the `init(forLocale:usage:)` of the unit classes (locale
  dependent, with the formatting area), and the `NSMeasurement` members `canBeConverted(to:)`,
  `converting(to:)`, `adding(_:)` and `subtracting(_:)`: areas of their own.
- `ReferenceConvertible` is only checked for the conformance and for `ReferenceType` being
  `NSMeasurement`; no probe bridges with `as` yet. The declarations carry the
  `_ObjectiveCBridgeable` requirements the conformance needs (see "Bridging").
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

## The units

Sources (fetched 2026-12-08, one page at a time, more than one second apart): the class pages
of the Sources table, and the member pages
`https://developer.apple.com/documentation/foundation/<class>/<member>` of every member below
(the exact URL of each is in `api-docs/Foundation.json` under `url`).

Declarations [Unit], [Dim], [UC], [UCL], [NSM]
- `Unit`: a read-only `symbol: String`, `init(symbol:)`, and `init?(coder:)`; it conforms to
  `NSCopying`, `NSSecureCoding` and `Sendable`. It is meant to be subclassed; a direct subclass
  stands for a unit with no dimension.
- `Dimension`: `init(symbol:converter:)` is its designated initializer; a read-only `converter`
  (`@NSCopying`), and the class method `baseUnit() -> Self`. It inherits the conformances of
  `Unit`. The page of `baseUnit()` says the class itself is not to be used directly and that a
  subclass must override the method; what `Dimension.baseUnit()` itself does in Swift is not
  said beyond that.
- `UnitConverter`: abstract; `baseUnitValue(fromValue:)` and `value(fromBaseUnitValue:)`, which
  a subclass must override. Its page lists no `NSCoding`, `NSCopying` or `Sendable`.
- `UnitConverterLinear`: `init(coefficient:constant:)`, the convenience `init(coefficient:)`
  (the same with a constant of 0), read-only `coefficient` and `constant`, and `init?(coder:)`;
  `NSSecureCoding` and `Sendable` (the simulator refuses `Sendable`, see "Conformances" under
  "Members of the unit classes"). The conversion to the base unit is coefficient times value
  plus constant; the reverse is value minus constant, divided by the coefficient.
- `NSMeasurement`: `init(doubleValue:unit:)`, read-only `unit` (`@NSCopying`) and
  `doubleValue`, `init?(coder:)`; `NSCopying` and `NSSecureCoding`.
- The four `Unit*` classes have only the predefined units as class properties (`@NSCopying
  class var`, read-only) and the override of `baseUnit()`.

Predefined units, from the tables of [UL], [UM], [UD], [UT] (each is a `UnitConverterLinear`
with the coefficient given and a constant of 0 unless one is given):
- `UnitLength`, base `meters`: megameters Mm 1e6, kilometers 1000 (the table gives the symbol as
  `kM`; the oracle records `km`, see below), hectometers hm 100, decameters dam 10, meters m 1,
  decimeters dm 0.1, centimeters cm 0.01, millimeters mm 0.001, micrometers µm 1e-6,
  nanometers nm 1e-9, picometers pm 1e-12, inches in 0.0254, feet ft 0.3048, yards yd 0.9144,
  miles mi 1609.34, scandinavianMiles smi 10000, lightyears ly 9.461e15, nauticalMiles NM
  1852, fathoms ftm 1.8288, furlongs fur 201.168, astronomicalUnits au 1.496e11, parsecs pc
  3.086e16.
- `UnitMass`, base `kilograms`: kilograms kg 1, grams g 0.001, decigrams dg 0.0001, centigrams
  cg 0.00001, milligrams mg 1e-6, micrograms µg 1e-9, nanograms ng 1e-12, picograms pg 1e-15,
  ounces oz 0.0283495, pounds lb 0.453592, stones st 0.157473, metricTons t 1000, shortTons ton
  907.185, carats ct 0.0002, ouncesTroy "oz t" 0.03110348, slugs slug 14.5939.
- `UnitDuration`, base `seconds`: seconds sec 1 (the oracle records `s`, see below), minutes min 60, hours hr 3600. The table has
  no row for `milliseconds`, `microseconds`, `nanoseconds`, `picoseconds` (iOS 13.0 per their
  pages).
- `UnitTemperature`, base `kelvin`: kelvin K (1, 0), celsius °C (1, 273.15), fahrenheit °F
  (0.55555555555556, 255.37222222222427).
- The pages give decimal coefficients. The stored `Double` values are recorded bit for bit
  by the unit table probes cited below.

Oracle answers about the units (goldens under `conformance/goldens/Foundation/Measurement/`)
- `kilometers` has the symbol `km`, coefficient 1000 and constant 0: `description_basic`,
  `encode_json_dimension`. The documentation table's `kM` is wrong for the simulator, which wins.
- `celsius` encodes as coefficient 1 and constant 273.15 with symbol `°C`:
  `encode_json_temperature`; 100 °C converts to 373.15 K: `converted_temperature`.
- `miles` has the symbol `mi`: `converted_same_unit`.
- Two `Unit(symbol:)` objects with one symbol are `isEqual`: `add_unit_equal_symbols`; two
  plain units with different symbols are not: `equal_non_dimension`.
- A `UnitLength` decoded from symbol `km`, coefficient 1000, constant 0 is `isEqual` to
  `UnitLength.kilometers`: `decode_unit_equality`, so a dimension's equality does not need the
  same object.
- Every predefined unit's symbol, and its coefficient and constant to the bit
  (`units_table_length`, `units_table_mass`, `units_table_duration`,
  `units_table_temperature`, `units_duration_subsecond`). Where the tables above say otherwise
  the simulator contradicts them: miles 1609.344 (not 1609.34), lightyears 9460730472580800
  (not 9.461e15), astronomicalUnits symbol `ua` and 149597870700 (not `au`, 1.496e11), parsecs
  3.085677581491367e16 (not 3.086e16), stones 6.35029 (not 0.157473), seconds symbol `s` (not
  `sec`). The subsecond durations are milliseconds `ms` 0.001, microseconds `µs` 1e-6,
  nanoseconds `ns` 1e-9, picoseconds `ps` 1e-12. Every other coefficient, `fahrenheit`'s
  0.55555555555556 and 255.37222222222427 included, is the nearest double of the table's text,
  and every constant but those of `celsius` and `fahrenheit` is +0.0. 1500 ms is 1.5 s and 2 s is
  2000000 µs (`units_duration_milliseconds_convert`).
- Two reads of one class property are one object (`===`), for each of the four classes
  (`units_class_property_identity`).
- `isEqual` needs the same class: a `UnitLength` and a `UnitMass` of one symbol and converter
  are unequal both ways, and so are a `UnitLength` and a `Dimension` of one symbol and converter,
  while their two converters are equal (`equal_length_mass_same_symbol`). Two `UnitLength`s of
  one symbol are equal only with equal coefficient and constant, two of one converter only with
  one symbol (`equal_length_same_symbol_other_coefficient`).
- `baseUnit()` gives `m`, `kg`, `s`, `K` (`unit_base_unit_class`). On a user subclass of
  `UnitLength` with no members of its own it returns, typed as the subclass, a unit of symbol `m`
  that is `isEqual` to `UnitLength.meters` (`unit_base_unit_subclass`). The predefined unit's
  exact runtime class is covered by `units_coder_class_length`. A unit of such a subclass
  converts like a `UnitLength` (10 of coefficient 0.2286 is 2.286 m) and is a `UnitLength`
  (`unit_subclass_convert`).

Apple's official OSS: the Swift overlay of Measurement (swiftlang/swift, swift-5.4-RELEASE,
stdlib/public/Darwin/Foundation/Measurement.swift,
https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/Measurement.swift)
shows how the struct was written against these classes; where a golden of this area records a
point, the golden decides. In own words:
- `value` is a stored `var` and `unit` a stored `let`.
- Conversion: the same unit (`isEqual`) keeps the amount; otherwise the amount goes to the base
  unit through the source converter, and, unless the target is the base unit of the source's
  class (by `isEqual`), from there through the target converter. `convert(to:)` assigns the
  result of `converted(to:)`.
- The dimension `+` keeps the left unit when the units are `isEqual`, the dimension `-` when
  they are `==`; otherwise both go to the base unit and the result carries
  `type(of: lhs.unit).baseUnit()`.
- The plain `+` and `-` require `isEqual` units and stop the process otherwise.
- `==`: equal units (`==` on the objects) compare amounts; otherwise, when both units are
  dimensions whose classes have equal base units, the base-unit amounts are compared; anything
  else is not equal. `<` follows the same path and stops the process where `==` would answer
  false for want of a common base.
- `hash(into:)`: a dimension feeds the base-unit amount only; a plain unit feeds the unit and
  the amount.
- `description` and `debugDescription` are the amount's own description, a space, and the
  symbol; the mirror has the children `value` (the amount) and `unit` (the symbol, a string),
  with display style `struct`.
- Coding: keyed container with `value` and `unit`; `unit` nests `symbol` and, only when
  `UnitType` is a `Dimension` type, `converter` with `coefficient` and `constant`. Decoding
  builds a new unit of `UnitType` through `init(symbol:converter:)` or `init(symbol:)` on the
  metatype; encoding a dimension whose converter is not a `UnitConverterLinear` stops the
  process.

Bridging
- `ReferenceType` and `_ObjectiveCType` are `NSMeasurement`; `_bridgeToObjectiveC` makes an
  `NSMeasurement` of the amount and unit, the three bridges from Objective-C take its
  `doubleValue` and `unit`, the conditional one failing when the unit is not of `UnitType`
  (overlay, as above). The `_ObjectiveCBridgeable` requirements have no documentation page;
  their names and types are those of that file.

Unspecified about the units: confirm with a probe
- The symbols and coefficients of `milliseconds`, `microseconds`, `nanoseconds`,
  `picoseconds`: answered above (`units_duration_subsecond`).
- Whether each tabled symbol and coefficient is as the table writes it: answered above, the
  whole domain recorded (`units_table_length`, `units_table_mass`, `units_table_duration`,
  `units_duration_subsecond`, `units_table_temperature`).
- Whether a predefined class property gives the same object on every read: yes
  (`units_class_property_identity`).
- Whether `Dimension.isEqual` compares the class, the symbol, the converter: all three
  (`equal_length_mass_same_symbol`, `equal_length_same_symbol_other_coefficient`).
- Whether `UnitConverterLinear` overrides `isEqual`: two converters with one coefficient and
  constant are equal (`equal_length_mass_same_symbol`).
- `UnitLength(symbol:)` with no converter: whether it compiles (a diagnostic) and, if so, what
  `converter` it has. A probe that does not compile has no golden, and one that compiles would
  break the build on whichever side rejects it, so no probe records this; every probe names
  the designated `init(symbol:converter:)` instead. The oracle's build diagnostic for any probe
  that calls `init(symbol:)` on a `Dimension` class is where it would show.
- `Unit.copy(with:)` and `NSMeasurement.copy(with:)`: the copy is the original (`===`) for a
  plain unit, a predefined unit, a custom dimension and a measurement, which keeps its amount
  (`unit_copy_identity`, `nsmeasurement_copy_identity`).


What the implementation takes for the units:
- The predefined units are the oracle's table above, each one object made on first read.
- `Unit.isEqual` is true for the same object, or for an object of the same class (`type(of:)`)
  and an equal symbol; `Dimension.isEqual` also needs an equal converter;
  `UnitConverterLinear.isEqual` compares `coefficient` and `constant` (the goldens above). The
  same-class test is in `Unit.isEqual`, so it also holds for plain units: a `Unit` and a
  `UnitLength`, a `Dimension` or a user subclass of `Unit` of one symbol are unequal both ways,
  two objects of one user subclass and one symbol are equal, and two `Measurement`s of plain
  units of one symbol are `==` and add and subtract (`equal_plain_unit_class`,
  `equal_plain_unit_measurement`). The hash of a unit is that of its symbol and that of
  a linear converter is that of its coefficient and constant, so equal objects hash alike.
- `Unit.copy(with:)` and `NSMeasurement.copy(with:)` return the receiver (swift-corelibs-foundation,
  Apple's official OSS, Sources/Foundation/Unit.swift; `unit_copy_identity`,
  `nsmeasurement_copy_identity`).
- `baseUnit()` of a unit class or any subclass of it returns the unit class's own base unit
  object (`unit_base_unit_subclass`): on empty subclasses of `UnitMass`, `UnitDuration` and
  `UnitTemperature` it gives `kg`, `s` (`isEqual` to `seconds`) and `K` (`isEqual` to `kelvin`)
  (`unit_base_unit_subclass_mass`, `_duration`, `_temperature`); units of such subclasses convert
  as their unit class does: 2 of coefficient 6350.29318 is 12700586.36 g, 2 of 1209600 is
  2419200 s, 900 of 5/9 is 500 K (`unit_subclass_convert_mass`, `_duration`, `_temperature`).
- `Dimension.baseUnit()` and the two methods of `UnitConverter` itself stop the process: their
  pages require a subclass to override them.
- The decoder makes its unit by sending `initWithSymbol:converter:` (or `initWithSymbol:`) to
  the class of `UnitType`, so `init(symbol:)` and `init(symbol:converter:)` stay non-`required`
  as the pages declare them.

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
  `hash_set_dedup`, `hash_dictionary_key`. These record only equality, never a `hashValue`,
  which is seeded and differs from run to run. N8 below records `NSMeasurement`'s raw `hash`.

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

## Oracle answers

The goldens of the public probes (`conformance/goldens/Foundation/Measurement/`) answer the
"Unspecified" items above as follows, and the implementation follows them:
- NaN, the infinities and negative zero are stored as given (`init_nonfinite`,
  `init_negative_zero`, `value_set_nonfinite`); `unit` is the object passed in
  (`unit_same_instance`); an empty symbol and a plain unit are accepted (`unit_empty_symbol`,
  `init_custom_unit`); a copy's `value` is its own (`value_copy_independent`).
- Converting to an `isEqual` unit keeps the amount exactly (`converted_same_unit`,
  `convert_same_unit`); 26.2 mi to km and back is exact (`converted_round_trip`); 100 °C is
  373.15 K (`converted_temperature`); infinity stays infinite and NaN stays NaN
  (`converted_nonfinite`). The simulator allows a cross-dimension conversion through
  `Measurement<Dimension>` despite the same-dimension requirement in [converted]. The golden
  records 2000000 g for 2 km converted to `UnitMass.grams` (`converted_other_dimension`). Converting a copy
  from 3 km to 3000 m leaves the original at 3 km (`convert_copy_independent`).
- The plain `+` and `-` keep the left unit, and two plain units of one symbol are equal
  (`add_unit_basic`, `add_unit_equal_symbols`, `subtract_unit_equal_symbols`); the dimension `+`
  keeps an equal unit and otherwise gives the base unit (`add_dimension_same_unit`,
  `add_dimension_mixed`, `add_dimension_mixed_nonbase`), and two distinct custom units of one
  symbol and coefficient count as the same unit (`add_dimension_equal_custom_units`); 10 °C +
  20 K is 303.15 K and 30 °C - 10 K is 293.15 K (`add_dimension_temperature`,
  `subtract_dimension_temperature`); infinity minus infinity is NaN and an overflow is infinity
  (`add_unit_infinities`); `x - x` is +0.0 (`subtract_unit_self`).
- The scalar operators are IEEE arithmetic on the amount (`multiply_left_zero` keeps -0.0,
  `multiply_left_nonfinite`, `multiply_right_nan`, `divide_by_zero`,
  `divide_scalar_by_zero_value`), and the two products are bit-identical
  (`multiply_right_matches_left`).
- `<` and `==` across units of one dimension compare the base amounts exactly, without a
  tolerance and whichever side is first (`less_mixed_units`, `less_equal_values`, `less_sorted`,
  `less_min_max`, `equal_mixed_units`, `equal_mixed_inexact`); NaN is unordered and unequal
  (`less_nan`, `equal_nan`); `-0.0 == 0.0` (`equal_negative_zero`); two dimensions of different
  classes and two plain units of different symbols are unequal (`equal_different_dimensions`,
  `equal_non_dimension`); `<` of one plain unit compares the amounts (`less_non_dimension`); the
  derived operators agree (`less_derived_operators`, `equal_not_equal_operator`).
- `description` and `debugDescription` are the amount as Swift's `Double` writes it, a space and
  the symbol: `5.0 km`, `1e+21 m`, `1.5e-07 m`, `nan m`, `-inf m`, `-0.0 m`, `3.0 ` for an empty
  symbol (`description_basic`, `description_value_forms`, `description_custom_symbol`,
  `description_interpolation`, `debug_description_basic`, `debug_description_reflecting`,
  `debug_description_nonfinite`).
- The mirror has the children `value` (a `Double`) and `unit` (the symbol as a `String`, not the
  unit object), in that order, with display style `struct` (`mirror_child_labels`,
  `mirror_child_values`, `mirror_display_style`).
- Equal measurements hash alike, across units of one dimension and for plain units of one
  symbol, also in `Set` and `Dictionary` (`hash_equal_same_unit`, `hash_equal_mixed_units`,
  `hash_non_dimension`, `hash_set_dedup`, `hash_dictionary_key`).
- The encoding is `{"unit":{"converter":{"coefficient":..,"constant":..},"symbol":..},"value":..}`
  for a dimension and has no `converter` for a plain unit (`encode_json_dimension`,
  `encode_json_temperature`, `encode_json_unit`); decoding needs `value` first and, for a
  dimension, `converter`, each missing key giving `keyNotFound` of its name
  (`decode_missing_value`, `decode_missing_converter`); a decoded measurement and its unit equal
  the originals (`decode_json_dimension`, `decode_json_unit`, `decode_round_trip`,
  `decode_unit_equality`); the encoding of km decodes as a `UnitMass` of symbol `km` worth 1000
  kg (`decode_other_dimension_type`).

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), so these stay open; the
implementation may do whatever the documentation permits (PROMPT.md §3):

- `+` and `-` of the `Unit` overloads with units that are not equal ([-U] makes equality a
  requirement and names no outcome for breaking it).
- `<` for a pair that "cannot be compared" [<], such as two different plain units or two
  dimensions.
- Encoding a measurement whose unit has a converter that is not linear.
- For each of the eight classes added for NSCoding, compare two reads of the
  property above and a call to `baseUnit()` by identity and symbol. Each Y10
  converter has coefficient 1 and constant 0. Nashi uses the corresponding
  unit as the base and shares it as for the four original classes.

Equality of plain units across classes, copy identity and `baseUnit()` of the other unit
subclasses return a value and are recorded: `equal_plain_unit_class`,
`equal_plain_unit_measurement`, `unit_copy_identity`, `nsmeasurement_copy_identity`,
`unit_base_unit_subclass_mass`, `_duration`, `_temperature`, `unit_subclass_convert_mass`,
`_duration`, `_temperature`.

## Probes

Each catalog entry names a compile probe (PROMPT.md §7.5 item 2). The behavior
probes below and in "Members of the unit classes" exercise the types through their public
members and operators. The `Measurement` conformance to `ReferenceConvertible` is checked
at compile time as described in "Scope".
The additional dimensions listed above have 16 compile probes for their classes and
predefined properties. Their archive behavior is covered in [NSCoding Y10](NSCoding.md).

The `Measurement` conformance to `Sendable` listed by [M] also has behavior probes.
They capture a measurement in a closure typed `@Sendable` and run it synchronously on a
dispatch queue. `measurement_sendable_read` records the amount and symbol,
`measurement_sendable_signed_zero` records the sign of a zero amount, and
`measurement_sendable_convert` records the converted copy's amount and the original amount.
The public goldens record 12.5 with symbol `points`, a negative sign for the zero amount,
and 1250 for the converted copy with the original still at 1.25, respectively.
The holdout repeats the amount and symbol read with different inputs.

For the members and conformances of the unit and converter classes and `NSMeasurement`, see
"Members of the unit classes" for the compile mapping and the behavior groups. That section also
records the simulator's rejection of a positive `UnitConverterLinear: Sendable` check. The
holdout repeats the main behavior groups with other units and amounts. A compile probe records
one value because a probe that records nothing stops the run;
`compile_unit` records that the key path to `unit` is not writable, which is how
a probe can tell `let` from `var`. `compile_less` and `compile_equal` bind the operators to a
function type with two different unit types, which only the two-parameter generic form accepts.

No probe depends on the locale, the time zone, the clock, or the file system.

## Declarations

`Foundation/Measurement` is listed in `conformance/TARGET_AREAS.txt`. The code is in
`ThirdParty/swift-overlay/Sources/Foundation/Measurement.swift` (the struct, its operators and
conformances, and the `_ObjectiveCBridgeable` requirements) and, in
`Sources/Foundation/Measurement/`, `Units.swift` (`Unit`,
`Dimension`, the converters, the twelve unit classes) and `NSMeasurement.swift`.
The keyed decoders for `Unit`, `Dimension`, `UnitConverterLinear` and `NSMeasurement`
and their encoders use the fields in [NSCoding Y10](NSCoding.md).
The original classes carry the Objective-C names of the pages'
Objective-C side (`NSUnit`, `NSDimension`, `NSUnitConverter`, `NSUnitConverterLinear`,
`NSUnitLength`, `NSUnitMass`, `NSUnitDuration`, `NSUnitTemperature`, `NSMeasurement`). Beyond
the page members they declare what the listed conformances require: `init?(coder:)` (also on
`Dimension`, which has a designated initializer of its own), `copy(with:)` for `NSCopying`, and
the `isEqual(_:)` and `hash` overrides of `Unit` and `UnitConverterLinear` that equality and
hashing of units rest on. The subclasses of `Unit` restate its `@unchecked Sendable`, which the
compiler requires.

## Probes added for the unit tables (review findings)

Public probes; the oracle's goldens (run of 2026-12-08) answer them as "Oracle answers about
the units" states. No probe ended the process.
- Symbol, coefficient and constant of every predefined unit, coefficients as the hex of their
  `bitPattern` so the exact double is recorded: `units_table_length`, `units_table_mass`,
  `units_table_duration`, `units_table_temperature`; the four subsecond durations:
  `units_duration_subsecond`, `units_duration_milliseconds_convert`.
- Whether two reads of a class property are one object: `units_class_property_identity`.
- Whether `Dimension.isEqual` looks at the class, symbol and converter:
  `equal_length_same_symbol_other_coefficient`, `equal_length_mass_same_symbol`.
- `baseUnit()` on the unit classes and on a user subclass: `unit_base_unit_class` (one step short),
  `unit_base_unit_subclass`, and `unit_subclass_convert` (a subclass instance converting).

## Members of the unit classes

Added 2026-12-13 for the 69 symbols of this area in `api-docs/Foundation.json` that had
no compile probe: the members of `Unit`, `Dimension`, `UnitConverter`, `UnitConverterLinear`,
`NSMeasurement`, the 48 predefined units of `UnitLength`, `UnitMass`, `UnitDuration` and
`UnitTemperature`, and the conformances `Unit : NSCopying, NSSecureCoding, Sendable`,
`UnitConverterLinear : NSSecureCoding`, `NSMeasurement : NSCopying, NSSecureCoding`.
It extends "The units" above and does not repeat it. Every statement is an own-words summary of
the cited page or golden; nothing is quoted. The probes named here are public probes of this
area (`conformance/probes/Foundation/Measurement/<name>.swift`); the holdout twins repeat
behavior groups, not the compile probes of the table below, with other units and amounts.

The backlog's count of 70 includes the documented `UnitConverterLinear : Sendable`
conformance. It is not a symbol of this platform: the oracle compiler rejects the constrained
check (see "Conformances"), and where the documentation and the simulator disagree the
simulator decides. `api-docs` therefore has no entry for it, and the other 69 each name a
compile probe with a golden. No positive compile probe can be written for the 70th: the form
that states the requirement is the one refused, a build that passes only by relaxing the
diagnostic (such as a `@preconcurrency` import) would not show that the conformance exists,
and `Sendable`, a marker protocol, cannot be named in an `is` or `as?` check
([SE-0302](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0302-concurrent-value-and-concurrent-closures.md)).
What is observed instead is the absence, by `unitconverterlinear_sendable_overload` and its
holdout twin. The public golden records `false` for both `UnitConverterLinear` and
`UnitConverter`, with `true` for the `Unit` control. An official simulator release that
accepts the constrained check would reopen the catalog decision.

The three detached-task probes exercise conversion and property access through unchecked
holders. Those outcomes are behavior coverage for the converter APIs. The overload probe
and the compiler diagnostics under "Conformances" are the evidence for Sendable availability.

### Sources of this section
Fetched 2026-12-13 from developer.apple.com, one page at a time, more than one second apart.

| Tag | Page |
|---|---|
| [Unit] | https://developer.apple.com/documentation/foundation/unit |
| [U.symbol] | https://developer.apple.com/documentation/foundation/unit/symbol |
| [U.init] | https://developer.apple.com/documentation/foundation/unit/init(symbol:) |
| [U.coder] | https://developer.apple.com/documentation/foundation/unit/init(coder:) |
| [D.init] | https://developer.apple.com/documentation/foundation/dimension/init(symbol:converter:) |
| [D.conv] | https://developer.apple.com/documentation/foundation/dimension/converter |
| [D.base] | https://developer.apple.com/documentation/foundation/dimension/baseunit() |
| [UC] | https://developer.apple.com/documentation/foundation/unitconverter |
| [UC.to] | https://developer.apple.com/documentation/foundation/unitconverter/baseunitvalue(fromvalue:) |
| [UC.from] | https://developer.apple.com/documentation/foundation/unitconverter/value(frombaseunitvalue:) |
| [UCL] | https://developer.apple.com/documentation/foundation/unitconverterlinear |
| [UCL.c] | https://developer.apple.com/documentation/foundation/unitconverterlinear/coefficient |
| [UCL.k] | https://developer.apple.com/documentation/foundation/unitconverterlinear/constant |
| [UCL.i1] | https://developer.apple.com/documentation/foundation/unitconverterlinear/init(coefficient:) |
| [UCL.i2] | https://developer.apple.com/documentation/foundation/unitconverterlinear/init(coefficient:constant:) |
| [NSM] | https://developer.apple.com/documentation/foundation/nsmeasurement |
| [NSM.init] | https://developer.apple.com/documentation/foundation/nsmeasurement/init(doublevalue:unit:) |
| [NSM.unit] | https://developer.apple.com/documentation/foundation/nsmeasurement/unit |
| [NSM.dv] | https://developer.apple.com/documentation/foundation/nsmeasurement/doublevalue |
| [UL.km] | https://developer.apple.com/documentation/foundation/unitlength/kilometers (one class property page; the others have the same shape, URLs in `api-docs`) |
| [UD.ms] | https://developer.apple.com/documentation/foundation/unitduration/milliseconds |

The unit class pages [UL], [UM], [UD], [UT] and [Dim] are cited under "Sources" above.

Goldens cited (oracle answers): `conformance/goldens/Foundation/Measurement/<name>.json` for the
names this memo cites, and `conformance/goldens/Foundation/NSCoding/` `r10_measurement_classes`,
`r10_measurement_class_only`, `y10_archive_measurement`, `y10_archive_measurement_mass`,
`y10a_calls_measurement`.

### Documented behavior (unit members)

`Unit` [Unit], [U.symbol], [U.init], [U.coder]
- An abstract unit of measure made of a symbol; meant to be subclassed, a direct subclass being a
  unit without dimension (a count, a score). Dimensional units should use a `Dimension` subclass.
- `symbol` is read-only. The page describes it as the short, standard text that marks a number
  as a quantity of the unit, falling back on the unit's lowercase name when there is no standard
  abbreviation; it may carry a metric prefix (`kg`, `µg`). Nothing is said about validation.
- `init(symbol:)` makes a unit with that symbol; no restriction on the text is stated.
- `init?(coder:)` has a page with the declaration only (no text).

`Dimension` [D.init], [D.conv], [D.base]
- `init(symbol:converter:)` is the designated initializer and stores the symbol and the
  converter, which expresses the unit in the dimension's base unit.
- `converter` is read-only and declared `@NSCopying`.
- `baseUnit()` gives the unit the subclass defines all its other units from. On `Dimension`
  itself the page says the class is not to be used directly (it describes a `nil` return, which
  the Swift declaration `-> Self` cannot express); a subclass must override it and give its base
  unit a converter that returns its input both ways, for example a linear converter of
  coefficient 1.

`UnitConverter` [UC], [UC.to], [UC.from]
- Abstract; a subclass must implement both methods and may use any mapping (logarithmic,
  exponential, ...). Linear units should use `UnitConverterLinear` instead.
- `baseUnitValue(fromValue:)` turns an amount of the converter's unit into the base unit;
  `value(fromBaseUnitValue:)` does the reverse. The pages' examples (1 mile is 1609.34 m,
  2.20462 base kilograms are 1 pound) are illustrations; the oracle's table (`units_table_*`)
  gives miles 1609.344.

`UnitConverterLinear` [UCL], [UCL.c], [UCL.k], [UCL.i1], [UCL.i2]
- To the base unit: coefficient times value plus constant. From the base unit: the value minus
  the constant, divided by the coefficient. A pure scale has constant 0.
- `init(coefficient:constant:)` stores both; `init(coefficient:)` is a convenience initializer
  equal to the former with a constant of 0. Both properties are read-only.
- No validation of a zero, negative or non-finite coefficient is described.

`NSMeasurement` [NSM], [NSM.init], [NSM.unit], [NSM.dv]
- An immutable reference object holding a `Double` and a `Unit`; `init(doubleValue:unit:)`
  stores both; `unit` (`@NSCopying`) and `doubleValue` are read-only. `Measurement` bridges to it.

Predefined units [UL.km], [UD.ms] and the class pages
- Each is a read-only `@NSCopying class var` of its class with a one-line page. All from iOS 10.0
  except `milliseconds`, `microseconds`, `nanoseconds`, `picoseconds`, from iOS 13.0.

Conformances
- [Unit] lists `NSCopying`, `NSSecureCoding`, `Sendable`; [UCL] lists `NSSecureCoding` and
  `Sendable`; [NSM] lists `NSCopying` and `NSSecureCoding`. [UC] lists none of them.
- Oracle compiler diagnostic (run `001797180884604-f0c7598e`), which overrides [UCL]:
  `UnitConverterLinear` where `Sendable` is required is refused, the conformance of
  `UnitConverter` to `Sendable` being unavailable in iOS (marked `@_nonSendable(_assumed)`) and
  the subclass inheriting it. The `api-docs` entry `UnitConverterLinear:Sendable` is removed and
  no probe requires the conformance. For the same reason a converter used in a detached task
  and again outside it does not compile. Run `001797181035741-24c8ce9a` showed that declaring
  it `nonisolated(unsafe)` does not lift the refusal (diagnostic `SendingRisksDataRace`), so
  `unitconverterlinear_sendable_task` and `unitconverterlinear_sendable_two_tasks` hand the
  converter to their tasks inside an `@unchecked Sendable` holder.
- The refusal itself is observed by `unitconverterlinear_sendable_overload`, which builds: it
  offers each type to an unconstrained overload answering `false` and a `Sendable`-constrained
  one answering `true`, and records which is chosen for `UnitConverterLinear`, `UnitConverter`
  and, as the control, `Unit`. The golden records `false` for both converter classes and
  `true` for `Unit`.
- The detached-task goldens record completion in each case. The round trip returns 7
  (`unitconverterlinear_sendable_convert`), the task reads coefficient 2 and observes the
  same instance (`unitconverterlinear_sendable_task`), and the two tasks return 11 in
  the to-base direction and 2 in the from-base direction
  (`unitconverterlinear_sendable_two_tasks`). These values describe converter use
  through the unchecked holder.

### Oracle answers already recorded

- Symbols, coefficients and constants of all 48 predefined units, to the bit, and that each
  class property is one object on every read: see "Oracle answers about the units" above
  (`units_table_*`, `units_duration_subsecond`, `units_class_property_identity`).
- `copy()` of a plain unit, a predefined unit, a custom dimension and an `NSMeasurement` is the
  receiver (`unit_copy_identity`, `nsmeasurement_copy_identity`).
- `baseUnit()` of the four classes and of empty user subclasses (`unit_base_unit_*`).
- `isEqual` of units and of linear converters (`equal_length_*`, `equal_plain_unit_*`).
- Keyed archive of `NSMeasurement(doubleValue: 1.5, unit: UnitLength.meters)`, secure coding off
  (`y10_archive_measurement`): the measurement's dictionary has `NS.value` (a real) and `NS.unit`;
  the unit's has `NS.symbol`, `NS.converter` and `NS.specifier` (1280 for meters,
  confirmed as a binary plist integer by `unit_coder_reread_specifier_type`); the
  converter's has `NS.coefficient` and `NS.constant` (reals); the class chains are
  `NSMeasurement, NSObject`, `NSUnitLength, NSDimension, NSUnit, NSObject` and
  `NSUnitConverterLinear, NSUnitConverter, NSObject`. For 7.5 g (`y10_archive_measurement_mass`)
  the golden records the numeric specifier value 1536 and the class `NSUnitMass`. The
  golden reports the value without the binary plist scalar type.
  `encode(with:)` of an `NSMeasurement` sends exactly two calls: the double under
  `NS.value`, then the unit object under `NS.unit` (`y10a_calls_measurement`).
- An archived `NSMeasurement` of 2.5 m decodes with `ofClasses: [NSMeasurement, UnitLength]` to
  2.5 and symbol `m` with a unit that is not `===` `UnitLength.meters`, and also decodes with
  `ofClass: NSMeasurement.self` alone without throwing and not nil (`r10_measurement_classes`,
  `r10_measurement_class_only`).

- `unit_symbol_plain` records `pts`, and `unit_symbol_dimension` records `hand` and `km`
  through references typed as `Unit`. `unit_symbol_unicode` records the original scalar sequences
  for the empty string, a string with spaces, the micro sign, Greek mu and a decomposed accent.
- Two units initialized with the same symbol are distinct objects that compare equal and have
  matching hashes (`unit_init_symbol_distinct`). The inherited initializer preserves the
  subclass and symbol (`unit_init_symbol_subclass`), and a 10,000-character symbol keeps its
  full character count (`unit_init_symbol_long`).
- `unit_coder_plain_round_trip` reads an equal, distinct object of class `Unit` with symbol
  `pts`. `unit_secure_in_array` reads the two unit symbols `pts` and `goal`.
- `unit_coder_specifier_table` records the archive specifier for all 48 predefined units in
  this area. It records the numeric value −1 for the custom length and the absence of a
  specifier key for the plain unit. The table reports numeric values. The meters archive's
  scalar type is established separately by `unit_coder_reread_specifier_type`.
- `unit_coder_dimension_round_trip` reads both the custom length and Fahrenheit as equal
  units with identical converter bits. The custom length retains its runtime class.
- `unit_coder_predefined` reads a grams root as a distinct, equal unit and reads the kilometers
  root with only `Unit` allowed, yielding the symbol `km`. With only `NSMeasurement` allowed,
  `nsmeasurement_coder_classes` reads measurements containing a plain unit (`pts`) and a
  dimension (`ft`).
- `unit_copy_zone` records that both copy entry points return the receiver for a plain unit and
  a subclass inheriting the copy implementation. `nsmeasurement_copy_zone` records that
  `copy(with: nil)` returns the measurement itself.
- `unit_secure_subclass_read` reports `NSCocoaErrorDomain` 4866 during secure archive creation
  for a private subclass that inherits `supportsSecureCoding`. No read is reached.
  `unit_supports_secure_coding` separately records that a user subclass inherits a true
  `supportsSecureCoding`. U5 records the archive results when visibility and the override vary.
- The repaired `unit_secure_named_subclass_read`, `unit_secure_named_subclass_superclass`,
  `unit_secure_named_dimension_read` and `unit_secure_named_dimension_superclass` all archive
  and read successfully and return objects of the original subclass, including when the
  allowed class is its superclass. The decoded symbols are `goal`, `point`, `cubit` and
  `span`, respectively.
- The classes tested in `unit_supports_secure_coding` all report true, including the app
  subclass. `UnitConverterLinear` and `NSMeasurement` also report true
  (`linear_supports_secure_coding`, `nsmeasurement_supports_secure_coding`).
- The kilometers converter is linear with coefficient 1000 and constant +0.0
  (`dimension_converter_predefined`, `units_table_length`).
- `dimension_init_converter_identity` records that a dimension stores the converter instance
  passed to its initializer. `dimension_base_unit_identity` records that `baseUnit()` returns
  the predefined meters, kilograms, seconds and kelvin instances for length, mass, duration
  and temperature, respectively.
- The kilometers converter returns 1500 for a forward input of 1.5 and 1.5 for a reverse
  input of 1500. The Fahrenheit converter returns bits `0x407112666666668d` for 32 to base
  and `0x403ffffffffffb99` for 273.15 from base
  (`converter_to_base_linear`, `converter_from_base_linear`).
- `converter_to_base_fused` records −2⁻⁵⁴ for a coefficient of 1/3, constant −1 and input 3,
  which identifies a fused multiply-add.
- `converter_to_base_nonfinite` records +0.0 for a −0.0 input to the kilometers converter.
  The kilometers and Celsius converters both preserve the signs of the tested infinities and
  return NaN for a NaN input in this direction.
- `converter_from_base_division` records the correctly rounded quotients for 7 divided by 10
  and 7 divided by 3, distinguishing division from multiplication by rounded reciprocals.
- `converter_from_base_nonfinite` records −0.0 for a −0.0 base value converted to kilometers
  and −273.15 for the same base value converted to Celsius. Both converters preserve the
  signs of the tested infinities and return NaN for a NaN base value.
- The meters converter returns +0.0 when converting −0.0 to the base unit and −0.0 when
  converting it from the base unit. It preserves the least positive subnormal in both directions
  and returns NaN and positive infinity for the corresponding inputs
  (`dimension_converter_base_unit`). The signed-zero result qualifies the base unit identity
  described in [D.base].
- `nsmeasurement_unit_copying` shows that the measurement stores a copy of the unit at
  initialization and returns it on subsequent reads. `nsmeasurement_isequal` shows equal
  measurements and matching hashes for equal amounts paired with equal units, including
  separate plain units of the same symbol. Measurements in different units compare unequal
  even when the amounts represent the same converted quantity.

- Repeated reads return the same converter for the custom and predefined dimensions tested
  (`dimension_converter_identity`). The square/square-root converter gives 9 m for 3 custom
  units and 4 custom units for 16 m (`dimension_init_custom_converter`). Converting 1 m into
  units of coefficient zero, −1, infinity and NaN gives positive infinity, −1, +0.0 and NaN,
  respectively. Converting 1 of each custom unit to meters gives +0.0, −1, positive infinity
  and NaN (`dimension_init_degenerate_converter`).
- Repeated base-unit calls return the same object for each predefined dimension
  (`dimension_base_unit_repeated`). With the custom base-unit override, addition and
  subtraction return 31 and 19 in unit `b` (`dimension_base_unit_override`).
- A custom-to-custom conversion logs the source's forward call followed by the destination's
  reverse call. The custom-to-meters conversion logs the source's forward call. The
  meters-to-custom conversion logs the destination's reverse call with argument 20.
  Both comparisons log the two custom converters' forward calls in operand order
  (`converter_subclass_calls`).
- Linear converters preserve the tested signed zeros, finite values, infinity, NaN and
  subnormal in both properties (`linear_properties_stored`). Repeated reads give the
  same bits, and reading through a dimension returns the stored values
  (`linear_properties_repeated`, `linear_properties_through_dimension`). The one-argument
  initializer stores +0.0 and compares equal, with matching hashes, to converters made with
  either signed zero constant (`linear_init_coefficient_constant`,
  `linear_init_coefficient_equal`). Distinct equal finite converters have matching hashes.
  Two separate converters with NaN coefficients compare unequal, and a NaN converter compares
  equal to itself (`linear_init_distinct`, `linear_init_nan_equal`). A zero coefficient with
  constant 5 gives NaN for reverse input 5 and positive infinity for input 6
  (`linear_init_zero_coefficient`).
- A secure linear converter archive carries `NS.coefficient` and `NS.constant`. The round
  trips recover coefficient 2 and constant 3 in one case, and a NaN coefficient and negative
  zero constant in the other (`linear_coder_round_trip`, `linear_coder_nan`).
- A value of 4 in a custom mass unit whose converter was initialized with coefficient 0.25
  converts to 1 kg (`linear_init_coefficient_convert`). An `NSMeasurement` initialized with
  2.5 and the predefined meters unit stores 2.5 and exposes the same unit instance
  (`nsmeasurement_init_stores`).
- `NSMeasurement` preserves the bit patterns of negative zero, positive infinity and the least
  positive subnormal. The NaN case records only that the result is NaN
  (`nsmeasurement_init_nonfinite`). A copy retains the value and unit
  object (`nsmeasurement_copy_fields`). A secure archive round trip recovers 7.25 °C with
  the original converter constant bits (`nsmeasurement_coder_round_trip`).

### Compile probes (unit members)

Each records one value (a probe that records nothing stops the run). `api-docs` names them under
`compileProbe`.

| Probe | Symbols | What it records |
|---|---|---|
| `compile_unit_symbol` | `Unit.symbol` | `\Unit.symbol` is not a `WritableKeyPath`; the symbol as `String` |
| `compile_unit_init_symbol` | `Unit.init(symbol:)` | `Unit.init(symbol:)` bound to `(String) -> Unit` |
| `compile_unit_init_coder` | `Unit.init(coder:)` | `Unit.init(coder:)` bound to `(NSCoder) -> Unit?` |
| `compile_dimension_init` | `Dimension.init(symbol:converter:)` | bound to `(String, UnitConverter) -> Dimension` |
| `compile_dimension_converter` | `Dimension.converter` | key path not writable, typed `UnitConverter` |
| `compile_dimension_base_unit` | `Dimension.baseUnit()` | `UnitLength.baseUnit()` typed `UnitLength` (the `Self` result) |
| `compile_unitconverter_methods` | `UnitConverter.baseUnitValue(fromValue:)`, `UnitConverter.value(fromBaseUnitValue:)` | both bound to `(UnitConverter) -> (Double) -> Double`; a subclass overriding both compiles |
| `compile_unitconverterlinear_properties` | `UnitConverterLinear.coefficient`, `.constant` | both key paths not writable, typed `Double` |
| `compile_unitconverterlinear_inits` | `UnitConverterLinear.init(coefficient:)`, `.init(coefficient:constant:)` | bound to `(Double) -> UnitConverterLinear` and `(Double, Double) -> UnitConverterLinear` |
| `compile_nsmeasurement_members` | `NSMeasurement.init(doubleValue:unit:)`, `.unit`, `.doubleValue` | init bound to `(Double, Unit) -> NSMeasurement`; both key paths not writable |
| `compile_units_length` | the 22 `UnitLength` class properties | each typed `UnitLength`; the count 22 |
| `compile_units_mass` | the 16 `UnitMass` class properties | each typed `UnitMass`; the count 16 |
| `compile_units_duration` | the 7 `UnitDuration` class properties | each typed `UnitDuration`; the count 7 |
| `compile_units_temperature` | the 3 `UnitTemperature` class properties | each typed `UnitTemperature`; the count 3 |
| `compile_unit_conformances` | `Unit:NSCopying`, `Unit:NSSecureCoding`, `Unit:Sendable` | `Unit` passed to generic functions constrained to each protocol |
| `compile_unitconverterlinear_conformances` | `UnitConverterLinear:NSSecureCoding` | as above |
| `compile_nsmeasurement_conformances` | `NSMeasurement:NSCopying`, `NSMeasurement:NSSecureCoding` | as above |

The rows above name 69 symbols: 15 initializers, properties and methods, the 48 predefined
units and 6 conformances. `UnitConverterLinear:Sendable` has no row, for the reason given at
the head of "Members of the unit classes".

### Behavior probes for details left unspecified in the documentation

Each item describes the inputs and what the public probe measures. The recorded results
are in the named goldens, with implementation-relevant answers summarized above. The probes
cover normal, boundary and interaction cases and may cover several symbols. Doubles are
recorded as the hex of `bitPattern` wherever the last bit decides.

#### U: `Unit`

- U1 `symbol` is the text given, unchanged: `Unit(symbol: "pts").symbol`
  (`unit_symbol_plain`); the empty string, a symbol with spaces, `"µ"` (U+00B5) against `"μ"`
  (U+03BC), and `"e\u{301}"`: whether each comes back with the same scalars (record the scalar
  values, not only the string) or normalized (`unit_symbol_unicode`); the symbol of a custom
  `UnitLength` and of `UnitLength.kilometers` read through a `Unit`-typed reference
  (`unit_symbol_dimension`).
- U2 `init(symbol:)`: whether two calls with one symbol give two objects (`!==`) that are
  `isEqual` with equal `hash` (`unit_init_symbol_distinct`); on a user subclass of `Unit`
  whether `type(of:)` is the subclass and the symbol kept (`unit_init_symbol_subclass`); a
  symbol of 10 000 characters: its `count` afterwards (`unit_init_symbol_long`).
- U3 `init?(coder:)`, driven through `NSKeyedArchiver.archivedData(withRootObject:
  requiringSecureCoding: true)` and `NSKeyedUnarchiver.unarchivedObject(ofClasses:from:)`:
  - `Unit(symbol: "pts")` read with `[Unit.self]`: whether it reads, the symbol, `isEqual` and
    `===` to the original, whether `type(of:) == Unit.self` (`unit_coder_plain_round_trip`).
  - `UnitLength(symbol: "hand", converter: UnitConverterLinear(coefficient: 0.1016))` and
    `UnitTemperature.fahrenheit` read with `[UnitLength.self, UnitTemperature.self,
    UnitConverterLinear.self]`: symbol, coefficient and constant bits, `isEqual` to the
    original, the class (`unit_coder_dimension_round_trip`).
  - A secure archive with `UnitMass.grams` as its root decodes to an equal, distinct unit.
    The kilometers archive decodes with just `ofClass: Unit.self`, and the returned unit's
    symbol is `km` (`unit_coder_predefined`).
  - The archive's unit dictionary keys (sorted) for a plain unit, a custom `UnitLength` and
    `UnitLength.kilometers`, read back with `PropertyListSerialization`; and `NS.specifier`
    for every predefined unit, `null` where the key is absent (`unit_coder_specifier_table`;
    the whole domain, see above).
- U4 `NSCopying`: `copy(with: nil)` against `copy()` (both `===` the receiver or not) for a
  plain unit and a user `Unit` subclass (`unit_copy_zone`); a copy used as a `Measurement` unit
  gives `===` on `Measurement.unit` (`unit_copy_measurement`); a copy of a custom dimension keeps
  `converter` `===` (`unit_copy_converter`).
  The copy used to construct a measurement is both its stored unit and the original unit
  (`unit_copy_measurement`). The copied dimension retains its original converter instance
  (`unit_copy_converter`).
- U5 `NSSecureCoding`: `supportsSecureCoding` of `Unit`, `Dimension`, `UnitLength`,
  `UnitTemperature` and a user subclass of `Unit` that does not override it
  (`unit_supports_secure_coding`); a secure archive of a user `Unit` subclass read with
  `ofClasses: [Unit.self]`: throws, nil or reads, and the class read
  (`unit_secure_subclass_read`); a secure archive of `Unit` inside an `NSArray` read with
  `[NSArray.self, Unit.self]` (`unit_secure_in_array`).
- U3 Every predefined length, mass, duration and temperature unit has a runtime class distinct
  from its declared class. Secure archiving and unarchiving returns an instance whose runtime
  class is the declared class, so the two runtime classes differ (`units_coder_class_length`,
  `units_coder_class_mass`, `units_coder_class_duration`, `units_coder_class_temperature`).
- U5 Secure archives of unit subclasses under an explicit archive name, given by
  `setClassName(_:for:)` on the archiver and `setClass(_:forClassName:)` on the unarchiver (an
  `@objc` name does not build on Linux). Errors of writing and reading, the symbol and the class
  read: a `Unit` subclass with the subclass allowed (`unit_secure_named_subclass_read`) and with
  only `Unit` allowed (`unit_secure_named_subclass_superclass`); a `UnitLength` subclass with
  the subclass allowed (`unit_secure_named_dimension_read`) and with only `UnitLength` allowed
  (`unit_secure_named_dimension_superclass`), `UnitConverterLinear` allowed in both. The four
  subclasses override `supportsSecureCoding` to true (see "Ended the process").
- U5 A secure archive requires a subclass of `Unit` to provide its own true
  `supportsSecureCoding` for the initializer case described under "Ended the process".
  `unit_secure_memberless_read` records `NSCocoaErrorDomain` 4866 for an internal, memberless
  subclass that inherits the property. `unit_secure_private_override_read` archives a private
  subclass with an override and reads it with only `Unit` allowed, recovering the original
  subclass and the symbol `goal`. Both use the runtime class name.
  These results distinguish the override requirement from Swift class visibility and explicit
  archive naming.
- U5 The override requirement also applies to the tested user subclasses of an
  `NSObject` class that adopts `NSSecureCoding` and to the tested subclass of
  `UnitConverterLinear`. The inherited property returns true, but secure archive creation
  throws `NSCocoaErrorDomain` 4866 for the memberless subclass
  (`secure_inherited_support_memberless`) and for the subclasses declaring their own
  `init(coder:)` (`secure_inherited_support_own_coder`,
  `linear_secure_inherited_support_own_coder`). The user subclass that also overrides
  `supportsSecureCoding` to return true archives successfully
  (`secure_overridden_support_own_coder`).
- U5 A subclass that shares both `initWithCoder:` and `supportsSecureCoding` with its superclass:
  a class made with `objc_allocateClassPair` and no added method, given to an instance with
  `object_setClass` (both public Objective-C runtime functions). Each probe records that the two
  method implementations are the superclass's and that the instance has the new class, then
  whether a secure archive is created or the error: for a subclass of an app's `NSSecureCoding`
  class (`secure_runtime_subclass_coder_base`) and of `Unit` (`unit_secure_runtime_subclass`).
  Both runtime-created subclasses archived successfully. In each case the golden confirms
  that the object had the new runtime class and shared both method implementations with
  its superclass. `secure_swift_subclass_initializer` records a distinct initializer
  implementation for each of the two memberless Swift subclasses tested.
- U6 `Sendable`: a unit created on the main thread and read in a `Task.detached` gives the same
  symbol and `===` (`unit_sendable_task`); the same for a converter
  (`unitconverterlinear_sendable_task`); and for a predefined unit read first inside two
  concurrent tasks: both reads `===` (`units_sendable_first_read`). Also a custom dimension used
  inside a task (`unit_sendable_dimension_task`), and a converter converting inside one task and
  shared by two (`unitconverterlinear_sendable_convert`,
  `unitconverterlinear_sendable_two_tasks`).
  The detached task returns the original plain unit with symbol `pts`. The custom dimension
  returns symbol `hand` and converts to 1.016 m. Both concurrent reads of the predefined unit
  return the same object as the main thread's read. The converter in the holder retains
  identity and coefficient 2 in the single-task read, round-trips 7 in the conversion probe,
  and yields 11 to base and 2 from base in the two-task probe.

#### D: `Dimension`

- D1 `init(symbol:converter:)`: whether `converter` is the object passed (`===`) or a copy, given
  `@NSCopying` and that `UnitConverter` is not `NSCopying` (`dimension_init_converter_identity`);
  a coefficient of 0, of `-1`, of `.infinity` and of `.nan`: the value of 1 m converted to such
  a unit and of 1 such unit converted to meters, bits (`dimension_init_degenerate_converter`); a
  user subclass of `UnitConverter` (base = value squared, value = square root) as the converter
  of a `UnitLength`: 3 of it converted to meters and 16 m converted to it
  (`dimension_init_custom_converter`).
- D2 `converter`: the class and values of `UnitLength.kilometers.converter` (is it a
  `UnitConverterLinear`, coefficient, constant) (`dimension_converter_predefined`); two reads `===`
  (`dimension_converter_identity`); `UnitLength.meters.converter`: `baseUnitValue(fromValue:)`
  and `value(fromBaseUnitValue:)` of `-0.0`, `.nan`, `.infinity`, `5e-324` give the input bits
  back or not (`dimension_converter_base_unit`).
- D3 `baseUnit()`: `UnitLength.baseUnit() === UnitLength.meters` and the same for the other
  three classes (`dimension_base_unit_identity`); two calls `===` (`dimension_base_unit_repeated`);
  a user subclass of `Dimension` that overrides `baseUnit()` with a unit of symbol `b`: whether
  `Measurement` addition and subtraction of two different units of it give a result of symbol `b`
  (`dimension_base_unit_override`).

#### C: `UnitConverter` and `UnitConverterLinear`

- C1 `baseUnitValue(fromValue:)`: 1.5 km and 32 °F to the base unit, bits
  (`converter_to_base_linear`); `.infinity`, `-.infinity`, `.nan`, and `-0.0` through
  `kilometers` and `celsius` (`converter_to_base_nonfinite`); coefficient `1.0 / 3.0`,
  constant `-1`, and value 3 (`converter_to_base_fused`). The oracle results above record
  positive zero from the kilometers converter and −2⁻⁵⁴ from the last probe.
- C2 `value(fromBaseUnitValue:)`: 1500 m to km and 273.15 K to °F, bits
  (`converter_from_base_linear`); the non-finite and `-0.0` inputs of C1
  (`converter_from_base_nonfinite`). With constant 0 and base value 7, the oracle records
  `0x3fe6666666666666` for coefficient 10 and `0x4002aaaaaaaaaaab` for coefficient 3
  (`converter_from_base_division`). Both bit patterns match the rounded quotient.
- C3 A user subclass of `UnitConverter` that logs its calls, as the converter of two
  `UnitLength`s `a`, `b`: the calls (method and argument) made by `Measurement(value: 2, unit:
  a).converted(to: b)`, by `converted(to: .meters)`, by a conversion from meters to `b`, and by
  `<` and `==` between them (`converter_subclass_calls`). Counted for both methods.
- C4 `coefficient` and `constant` store what they are given: `0`, `-0.0`, `-2.5`, `.infinity`,
  `.nan`, `.leastNonzeroMagnitude`, bits (`linear_properties_stored`); two reads give the same
  bits (`linear_properties_repeated`); a unit built from them reports the same through
  `(unit.converter as! UnitConverterLinear)` (`linear_properties_through_dimension`).
- C5 `init(coefficient:)`: the constant is `+0.0` (bits) (`linear_init_coefficient_constant`);
  `isEqual` and `hash` against `init(coefficient: x, constant: 0)` and against
  `init(coefficient: x, constant: -0.0)` (`linear_init_coefficient_equal`); a `UnitMass` made
  with it converts 4 units of coefficient 0.25 to 1 kg (`linear_init_coefficient_convert`).
- C6 `init(coefficient:constant:)`: two calls with identical finite arguments give distinct
  objects that compare equal and have matching hashes (`linear_init_distinct`). Two distinct
  converters initialized with a NaN coefficient compare unequal. The probe's self-comparison
  returns true (`linear_init_nan_equal`). With coefficient 0 and constant 5,
  `value(fromBaseUnitValue:)` returns NaN for 5 and positive infinity for 6
  (`linear_init_zero_coefficient`).
- C7 `UnitConverterLinear : NSSecureCoding`: `supportsSecureCoding` (`linear_supports_secure_coding`);
  a secure archive of `UnitConverterLinear(coefficient: 2, constant: 3)` alone read with
  `[UnitConverterLinear.self]`: coefficient, constant, the archive's keys
  (`linear_coder_round_trip`); with a `.nan` coefficient: bits after reading
  (`linear_coder_nan`).
- C8 The oracle rejects the documented `Sendable` conformance. See "Conformances" for the
  compiler diagnostic and `unitconverterlinear_sendable_overload` result, and U6 for the
  detached-task observations through unchecked holders.

#### N: `NSMeasurement`

- N1 `init(doubleValue:unit:)`, `doubleValue`, `unit`: 2.5 with `UnitLength.meters`:
  `doubleValue`, `unit === UnitLength.meters` (`@NSCopying` and a unit whose copy is itself)
  (`nsmeasurement_init_stores`); bit patterns for `-0.0`, `.infinity` and
  `.leastNonzeroMagnitude`, and classification for `.nan`
  (`nsmeasurement_init_nonfinite`); a plain `Unit` and a user subclass of `Unit` that overrides
  `copy(with:)` to return a new object: whether `unit` is the passed object or that copy
  (`nsmeasurement_unit_copying`). With `UnitMass.grams`, the getter preserves the tested
  positive and negative quiet NaNs bit for bit (`0x7ff8000000000001` and
  `0xfff8000000000abc`, respectively, in `nsmeasurement_init_nan_payload`).
- N2 `NSCopying`: `copy(with: nil)` `===` (`nsmeasurement_copy_zone`); a copy's `doubleValue`
  and `unit` (`nsmeasurement_copy_fields`); `isEqual` of two distinct measurements with one value
  and unit, and of two whose plain units are distinct objects of one symbol
  (`nsmeasurement_isequal`).
- N3 `NSSecureCoding`: `supportsSecureCoding` (`nsmeasurement_supports_secure_coding`); a secure
  archive of 7.25 `UnitTemperature.celsius` read with `[NSMeasurement.self,
  UnitTemperature.self, UnitConverterLinear.self]`: value, symbol, constant bits
  (`nsmeasurement_coder_round_trip`); a measurement of a plain `Unit` read with
  `[NSMeasurement.self]` only, and one of `UnitLength.feet` read the same way: throws (domain,
  code), nil or reads (`nsmeasurement_coder_classes`).
- N6 `hash` with one shared meters unit, each pair recording `isEqual` and whether the hashes
  match. Opposite signs for 1.5, 0.5 and `greatestFiniteMagnitude`, and the last against its
  next value down and against zero (`nsmeasurement_hash_signs`); the smallest subnormal against
  zero, its negation, its double and `leastNormalMagnitude`, and that against its negation
  (`nsmeasurement_hash_subnormal`); each infinity and NaN against zero, `+infinity` against
  `-infinity` and against NaN (`nsmeasurement_hash_nonfinite`).
- N7 `hash` beyond N6, each pair recording `isEqual` and whether the hashes match. With one
  meters unit, 1, 0.5, 1000000, 2⁵³ and 2⁶² against a neighboring `Double`, 1 on both sides
  (`nsmeasurement_hash_adjacent`); 2³², 2⁶³, 2⁶⁴, its neighbors and 2⁶⁵ against zero, 2048,
  4096, −2⁶⁴ and each other (`nsmeasurement_hash_wide`). One amount, 0 or 3, with meters and
  feet, meters and kilograms, meters and a same-symbol length unit of another converter, two
  plain symbols, a plain unit and meters of one symbol, and two equal plain units; also 1 km
  against 1000 m (`nsmeasurement_hash_units`).
- N9 Where the raw `hash`'s whole-number contribution changes near a half. With one shared
  meters unit, the raw hash of 0.5, 1.5 and 1000000.5 and of the `Double` immediately below
  and above each (`nsmeasurement_hash_half_boundary`). The value just below 0.5 tells apart
  rounding that value to the nearest integer (0) from taking the floor of its `Double` sum
  with 0.5 (1).
- U11 The U8 question for two more class clusters, a secure archive with
  `archivedData(withRootObject:requiringSecureCoding:)` and the inherited
  `supportsSecureCoding`: an `NSData` subclass that declares `init(coder:)`
  (`secure_cluster_data_own_coder`), and an `NSNumber` subclass with its own `initWithCoder:`
  (`secure_cluster_number_own_coder`). The latter is made with the Objective-C runtime, its
  methods taken from another class, and records that its initializer differs from `NSNumber`'s;
  a Swift subclass that declares `init(coder:)` would also have to declare `NSNumber`'s literal
  initializers. It also gives its own `encodeWithCoder:` and value accessors, so it does not
  rely on inherited primitives.
- U12 Which classes the override requirement of "Ended the process" reaches, over the Foundation
  secure-coding classes not settled by U8 and U11. The candidate rule: it does not apply when
  `classForKeyedArchiver` (which follows the public `classForCoder`) replaces the subclass with
  another class. Each probe makes a runtime subclass with its own `initWithCoder:` and an
  `encodeWithCoder:` that writes nothing, and records the inherited `supportsSecureCoding`,
  whether the archiver class is the subclass or the superclass, and whether a secure archive is
  created: `NSDate`, `NSValue`, `NSURL`, `NSOrderedSet`, `NSAttributedString`, `NSUUID`,
  `NSError` and `NSMeasurement` (`secure_family_*_own_coder`). Two controls separate the rule
  from membership of a class cluster: a subclass of an app's class that names its superclass as
  `classForCoder` (`secure_replaced_class_custom`), and an `NSData` subclass that names itself
  (`secure_kept_class_cluster`).

- U13 `NSObject.classForCoder`, which the U12 controls override. The documentation says it
  names the class a coder is to use in place of the receiver's, that `NSObject` answers the
  receiver's own class, and that private subclasses of a class cluster answer their public
  superclass
  (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/classforcoder).
  Its compile probe is `compile_NSObject_classForCoder`. `classforcoder_default` records it and
  `classForKeyedArchiver` for `NSObject`, an app's class and its subclass;
  `classforcoder_cluster` records whether instances of array, dictionary, string, data and set
  clusters answer the public class; `classforcoder_override_archive` records, for a subclass
  that overrides it and for a further subclass, the keyed archiver's class and the class and
  value read back from a non-secure archive. One holdout probe repeats the class queries (not
  the archive round trip) with other inputs. The archive checks depend on the answers for app
  subclasses as well: `classforcoder_app_string_subclass`, `classforcoder_app_data_subclass`,
  `classforcoder_app_set_subclass` and `classforcoder_app_number_subclass` record, for a runtime
  subclass with no added method of `NSString`, `NSMutableString`, `NSData`, `NSMutableData`,
  `NSSet`, `NSMutableSet`, `NSCountedSet` and `NSNumber`, whether `classForCoder` and
  `classForKeyedArchiver` are the subclass, that Foundation class, or another named class. A
  holdout probe asks the same of subclasses one level deeper, for some of these classes.
- U14 Whether the secure-coding checks apply to the class selected for archiving when the
  object's own class would pass them. `secure_replaced_class_unsupported`: the object's class
  overrides `supportsSecureCoding` to true and names a superclass that reports false.
  `secure_replaced_class_own_decoder`: the object's class passes the override requirement and
  names a superclass that has its own `init(coder:)` and only inherits a true value. Each records
  the archiver class, both `supportsSecureCoding` values, and whether the secure archive is
  created or the error. A holdout probe repeats the first with other inputs.

#### P: the predefined units

Each of the 48 predefined properties has a table golden that records its symbol and converter,
a to-base golden that uses it as the source, and a from-base golden that uses it as the
destination. The table probe for a subsecond duration is `units_duration_subsecond`.

| Class | Table probe | To-base probe | From-base probe |
|---|---|---|---|
| `UnitLength` | `units_table_length` | `units_length_to_base` | `units_length_from_base` |
| `UnitMass` | `units_table_mass` | `units_mass_to_base` | `units_mass_from_base` |
| `UnitDuration` | `units_table_duration`, `units_duration_subsecond` | `units_duration_to_base` | `units_duration_from_base` |
| `UnitTemperature` | `units_table_temperature` | `units_temperature_to_base` | `units_temperature_from_base` |

For the four base-unit properties themselves, P1 and P2 are same-unit conversions.
`dimension_converter_base_unit` calls the meters converter directly and exposes its
signed-zero behavior. P3 covers selected unit pairs. P4 and P5 add conversions from
centigrams and milliseconds. The tables and conversion probes record doubles as bits.
- P1 converts an amount of 3 in each predefined unit to its class's base unit. The direct
  converter's fused rounding is established by `converter_to_base_fused`. The P1 probes are
  (`units_length_to_base`, `units_mass_to_base`, `units_duration_to_base`,
  `units_temperature_to_base`). The length golden records 3000 m from 3 km and 3 m from 3 m.
  The mass golden records 3 kg from 3 kg and bits `0x3f689374bc6a7efa` kg from 3 g.
  The duration golden records 10800 s from 3 hr and bits `0x3f689374bc6a7efa`
  from 3 ms. The temperature golden records Kelvin results with bits
  `0x4071426666666666` from 3 °C and `0x4070109f49f49f6e` from 3 °F.
- P2 From the base unit: `Measurement(value: 1000, unit: base).converted(to: u).value` for each
  `u` (`(1000 - constant) / coefficient` by true division, or another rounding)
  (`units_length_from_base`, `units_mass_from_base`, `units_duration_from_base`,
  `units_temperature_from_base`). The length golden records 1 km and 1000 m from 1000 m.
  The mass golden records 1000000 g and bits `0x4197d783ffffffff` for centigrams
  from 1000 kg. The centigram result is the double immediately below 100000000.
  The duration golden records 1000000 ms and bits `0x426d1a94a1ffffff` for
  nanoseconds. The temperature golden records bits `0x4086b6cccccccccd` for
  Celsius and `0x4094f151eb851e78` for Fahrenheit from 1000 K.
- P3 Selected source and destination pairs: length 1 mi in ft, 1 in in cm, 1 NM in km,
  1 pc in ly, 1 au in km, 1 smi in mi, 1 fur in yd, 1 ftm in ft, 1 µm in nm, 1 Mm in hm, 1 dam
  in dm, 1 mm in pm, 1 m in cm; mass 1 lb in oz, 1 st in lb, 1 ton in t, 1 oz t in g, 1 ct in mg, 1 slug in
  lb, 1 dg in cg, 1 µg in ng, 1 pg in ng, 1 kg in lb; duration 1 hr in min, 1 min in ms, 1 ms in µs, 1 ns in
  ps, 1 s in ms; temperature −40 °C in °F, 0 °F in °C, 98.6 °F in °C, 0 °C in °F, 100 °C in °F
  (`units_length_pairwise`, `units_mass_pairwise`, `units_duration_pairwise`,
  `units_temperature_pairwise`).
  The mass and duration goldens record 16 oz per pound and 60 min per hour. One carat in
  milligrams is the double immediately above 200. One millisecond in microseconds and one
  nanosecond in picoseconds each produce the double immediately above 1000
  (`units_mass_pairwise`, `units_duration_pairwise`).
  The pairwise goldens record 5280 ft for 1 mi and the double immediately below 1000 nm
  for 1 µm (`units_length_pairwise`). They record Fahrenheit results with bit patterns
  `0xc0440000000001e2` for −40 °C and `0x406a7fffffffff40` for 100 °C
  (`units_temperature_pairwise`).
- P4 Centigrams as the source of a non-base pair: `Measurement(value: 1, unit:
  UnitMass.centigrams).converted(to: .milligrams)`, the value as bits and the unit's symbol
  (`units_mass_centigrams_convert`). The golden records the double immediately above 10
  (bits `0x4024000000000001`) and symbol `mg`.
- P5 Milliseconds as a source unit at a different magnitude from P1 and P3. The
  `units_duration_milliseconds_convert` golden records 1.5 seconds from 1500 milliseconds
  and 2000000 microseconds from 2000 milliseconds.
- P6 Each predefined property appears once as the source and once as the destination in
  conversions of 2.75 between distinct units of its class. The public goldens record the
  result bits for 22 length pairs, 16 mass pairs, seven duration pairs, and three
  temperature pairs. They include 2750 km from 2.75 Mm (`units_length_across_units`),
  2750 g from 2.75 kg (`units_mass_across_units`), and 165 min from 2.75 hr
  (`units_duration_across_units`). The temperature golden records Celsius from Kelvin as
  `0xc070e66666666666`, Fahrenheit from Celsius as `0x4042799999999761`, and Kelvin from
  Fahrenheit as `0x40700e666666668b` (`units_temperature_across_units`).
  The holdout covers the same behavior with different pairings and a different amount.

### Oracle answers to review questions

- U7 A length archive written under the name `NSUnitLength` without `NS.specifier` decodes
  both the custom unit and the meters-shaped unit. Both retain the encoded symbol and
  coefficient, neither is the meters singleton, and both re-encode a specifier of 0.0
  (`unit_coder_reread_missing_specifier`). The stand-in archives with explicit specifiers
  9999 or 1280 fail to decode with `NSCocoaErrorDomain` 4865, including the 1280 archive whose
  contents match meters (`unit_coder_reread_unknown_specifier`,
  `unit_coder_reread_known_specifier`, `unit_coder_reread_known_specifier_mismatch`).
  The error alone does not identify which archive field or metadata caused the failure.
- U8 For each tested class cluster subclass, the inherited `supportsSecureCoding` returns
  true and secure archive creation succeeds despite the subclass declaring its own
  `init(coder:)` (`secure_cluster_array_own_coder`, `secure_cluster_string_own_coder`,
  `secure_cluster_dictionary_own_coder`, `secure_cluster_set_own_coder`).

- N5 With one shared meters unit, amounts 1 and 1 have equal hashes, as do 3 and −3.
  The pairs 1 and 2, 1 and 1.5, and 7 and 1000000 have different hashes
  (`nsmeasurement_hash_amounts`).
- N6 With a shared meters unit, both signs of 1.5, 0.5 and the greatest finite magnitude
  have matching hashes. The greatest finite magnitude also collides with its next value down
  and with zero (`nsmeasurement_hash_signs`). The smallest subnormal collides with zero, its
  negation, its double and the least normal magnitude, which also collides with its own
  negation (`nsmeasurement_hash_subnormal`). Both infinities and the tested NaN collide
  with zero and with each other in the pairs tested (`nsmeasurement_hash_nonfinite`).
  Each pair reported in these three probes compares unequal.
- N7 Every adjacent-value pair tested has different hashes (`nsmeasurement_hash_adjacent`).
  At the upper end, 2³², 2⁶³ and both neighbors of 2⁶⁴ differ from zero. The value just
  below 2⁶⁴ differs from 2048, and the value just above 2⁶⁴ matches 4096. Zero and the
  tested signed multiples of 2⁶⁴ have matching hashes (`nsmeasurement_hash_wide`).
  At each of the tested amounts 0 and 3, changing the unit leaves the hash unchanged.
  One kilometer and 1000 meters have different hashes (`nsmeasurement_hash_units`).
- N8 With one shared meters unit, the raw hash matches for both signs of every tested
  amount. The integer amounts 0, 1, 2 and 1000000 give their product with 2654435761.
  The quarter and tenth give their fractional magnitude scaled by 2⁶⁴ and truncated
  to an integer. The 2.25 case adds the contributions of 2 and 0.25. For 0.5, 1.5
  and 1000000.5, the signed hash is the next integer's contribution minus 2⁶³
  (`nsmeasurement_hash_values`). Together with N6 and N7, these samples support
  mixing a rounded whole magnitude with its signed fractional remainder.
- N9 The raw hashes directly below and at 0.5 match. The raw hashes immediately
  below, at, and above each of 1.5 and 1000000.5 are distinct, as is the raw hash
  immediately above 0.5 (`nsmeasurement_hash_half_boundary`). These observations
  support adding 0.5 before flooring the fractional magnitude and bounding the
  negative remainder at −0.5 before scaling.
- N10 Every tested measurement compares equal to itself, including measurements of
  NaN and either infinity. Distinct measurements of the same signed infinity compare
  equal, and opposite infinities compare unequal. The tested pairs of distinct
  measurements involving NaN compare unequal for identical bits, differing signs,
  and differing payloads. Distinct measurements of either sign of zero compare equal.
  Each tested pair of distinct measurements has matching hashes, including pairs
  that compare unequal.
  Both goldens show these results with a shared meters unit and with separately
  created plain units of the same symbol, respectively
  (`nsmeasurement_isequal_nonfinite_same_unit`, `nsmeasurement_isequal_nonfinite_plain_units`).
- U11 The tested `NSData` and runtime-created `NSNumber` subclasses inherit a true
  `supportsSecureCoding` and archive successfully. The number probe additionally records
  that its `initWithCoder:` implementation differs from its superclass's
  (`secure_cluster_data_own_coder`, `secure_cluster_number_own_coder`).
- U12 The subclasses of `NSDate`, `NSValue`, `NSOrderedSet`, `NSAttributedString` and
  `NSUUID` reported their superclass as `classForKeyedArchiver` and archived successfully.
  The subclasses of `NSURL`, `NSError` and `NSMeasurement` reported their own class
  and threw `NSCocoaErrorDomain` 4866. Each of the eight `secure_family_*_own_coder`
  goldens records a distinct initializer and inherited true secure-coding support.
  The app-defined subclass selecting its superclass through `classForCoder` archived
  successfully (`secure_replaced_class_custom`). The `NSData` subclass selecting its
  own class threw the same 4866 error (`secure_kept_class_cluster`). The controls support
  applying the initializer check to the selected archive class. The UUID probe uses
  the declaration and API catalog entry from `Foundation/UUID`.
- U13 `NSObject` and both tested app-defined classes report their own class for both
  properties (`classforcoder_default`). The tested cluster instances report their public
  class through `classForCoder` (`classforcoder_cluster`). The app-defined subclass that
  overrides `classForCoder` and its child both archive and decode as the selected base
  class with the stored count of 7 (`classforcoder_override_archive`). Both properties
  report the Foundation base class for the runtime subclasses of `NSString`,
  `NSMutableString`, `NSData`, `NSMutableData`, `NSSet`, `NSMutableSet` and `NSNumber`.
  Both report the runtime subclass itself for `NSCountedSet`
  (`classforcoder_app_string_subclass`, `classforcoder_app_data_subclass`,
  `classforcoder_app_set_subclass`, `classforcoder_app_number_subclass`).
- U14 Both controls select the replacement class and throw `NSCocoaErrorDomain` 4866.
  The receiver's class reports true in both. The replacement reports false in
  `secure_replaced_class_unsupported` and inherits true with its own decoder in
  `secure_replaced_class_own_decoder`. Together with U12, these results support applying
  both secure-coding checks to the class selected for archiving.
- U9 A meters archive rewritten through property-list serialization with the specifier left
  untouched decodes a separate meters-shaped object and re-encodes 1280.0. Removing the field
  still decodes a separate meters-shaped object and re-encodes 0.0. Assigning the field any of
  0.0, 1280.0, 1536.0 or 9999.0 through the property-list dictionary yields
  `NSCocoaErrorDomain` 4865. Assigning the original numeric value still changes the outcome
  (`unit_coder_reread_specifier_only`). The golden records the field's numeric value and keys.

- U10 The meters archive stores `NS.specifier` as a two-byte binary plist integer.
  Replacing the field with the real 1280 yields `NSCocoaErrorDomain` 4865. Integer values
  0, 1280, 1536 and 9999 all decode as separate meters-shaped objects and re-encode
  the supplied integer (`unit_coder_reread_specifier_type`). The numeric values reported
  by U7 and U9 leave the plist scalar type unspecified. U10 directly compares the same
  value encoded as an integer and as a real. For the meters archive in U9, the
  matched 1280 controls isolate the effect of the scalar type. The other accepted
  integers show that the decoder can preserve a specifier different from the
  predefined unit’s while still returning the archived symbol and converter.

- N11 For each signed infinity, distinct measurements with meters compare equal in both
  receiver orders. Meters and kilometers, meters and kilograms, and plain units with
  different symbols all compare unequal in both orders
  (`nsmeasurement_isequal_infinity_units`). Together with N10, these observations support
  applying the usual unit equality check when the amounts are matching infinities.

### Not probed (unit members)

The override requirement in [Dim] and [UC] is the basis for trapping when dispatch reaches
the abstract implementation of `Dimension.baseUnit()` or either conversion method of
`UnitConverter`. This includes direct calls on the abstract class and calls on a subclass
that inherits the abstract method. There is no oracle result for those inputs. The public
`dimension_base_unit_identity` golden records successful overrides on the four predefined
classes. `dimension_base_unit_override` and `converter_subclass_calls` record successful
dispatch to user-defined overrides.

### Unit archives without a string symbol

The secure unarchiver returns a non-nil `UnitLength` for both probes' string controls.
With `NS.symbol` omitted, it throws `NSCocoaErrorDomain` 4865
(`unit_coder_missing_symbol`). With an `NSNumber` containing 7 as `NS.symbol`,
it returns a non-nil `UnitLength` (`unit_coder_number_symbol`). The fixtures write
a custom root under the class name `NSUnitLength` with a linear converter and
an integer specifier.

Re-archiving the returned unit writes 7 as an integer, −2.5 as a floating-point number,
and the string control as a string (`unit_coder_number_symbol_rearchive`). With either
numeric field, the decoded converter still exposes its coefficient of 2.5 and converts 2
to 5 base units (`unit_coder_number_symbol_unread`). When the field is the string `"7"`
or `"-2.5"`, the getter returns that text (`unit_coder_number_text_symbol_read`). Nashi
keeps the decoded numeric object for re-archiving and stops the process if the base
`Unit.symbol` getter reads that field (see "Ended the process").

## Ended the process

Source: the oracle run `001797182282399-a88b2aa8` of this area. The four public
`unit_secure_named_*` probes, as first written, ended the oracle host's process.

- Call: `NSKeyedArchiver.encode(_:forKey:)`, on an archiver made with
  `requiringSecureCoding: true`, after `setClassName(_:for:)` for the object's class.
- Object and state: a new instance of a Swift subclass of `Unit` or `UnitLength` that declares no
  members of its own (`Unit` with symbols "goal" and "point"; `UnitLength` with symbols "cubit"
  and "span" and a linear converter).
- Precondition: if the selected archive class is app-defined and subclasses a secure-coding class
  and has a distinct `initWithCoder:` implementation, it must override
  `supportsSecureCoding`. U12 bounds the requirement with the throwing archive API
  and the two controls that change the class selected for archiving. The two
  runtime-created subclasses in U5 shared both method implementations with their
  superclass and archived successfully.
- One step short and nearest inputs: `unit_secure_named_before_encode` (everything up to the
  encode, and the inherited `supportsSecureCoding`), `unit_secure_named_plain_unsecured` and
  `unit_secure_named_dimension_unsecured` (the same kinds of subclass, archived and read with
  secure coding off). The repaired `unit_secure_named_*` probes give the override.

Source: the oracle result `001797202436734-d03bf066`. The public
`unit_coder_number_symbol_read`, now discarded, ended the oracle host's process with an
uncaught `NSInvalidArgumentException` (the number does not respond to `length`).

- Call: the `symbol` getter of `Unit`.
- Object and state: a `UnitLength` returned by `NSKeyedUnarchiver.unarchivedObject` from an
  archive with an `NSNumber` as `NS.symbol` (integer 7 and −2.5 after a string control), a
  linear converter of coefficient 2.5 and an integer specifier.
- Precondition: the archived `NS.symbol` of a unit whose `symbol` is read must be a string.
- One step short and nearest inputs: `unit_coder_number_symbol_unread` (the same unit, its
  converter only), `unit_coder_number_symbol` (decoding alone),
  `unit_coder_number_symbol_rearchive` (archived again) and
  `unit_coder_number_text_symbol_read` (strings spelling the numbers).

## Declarations (unit members)

All 69 supported symbols are declared in `Sources/Foundation/Measurement/Units.swift` and
`NSMeasurement.swift`. The `api-docs` entries name the compile probes in the table.
`UnitConverter` declares its `Sendable` conformance unavailable, which also applies to
`UnitConverterLinear`. This matches both the constrained compiler diagnostic and the overload
selection recorded by `unitconverterlinear_sendable_overload`.
The keyed decoding probes U3, C7 and N3 exercise the archive keys listed under
"Oracle answers already recorded".
