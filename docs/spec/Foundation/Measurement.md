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
superclass. The members are listed under "The units" below; they have `api-docs` entries
without `compileProbe`, since no compile probe of this area names them one by one (the
behavior probes use most of them).

Not in this area, and absent from `api-docs` until their own areas add them:

- `formatted()`, `formatted(_:)`, `Measurement.FormatStyle`, `Measurement.AttributedStyle` [M]:
  locale-dependent formatting, an area of its own.
- `Specification`, `UnwrappedType`, `ValueType`, `defaultResolverSpecification` and the
  conformances `IntentValueConvertible`, `IntentValueExpressing`, `ElectricityInsightMeasure`
  [M]: they belong to AppIntents and EnergyKit.
- The other eighteen `Dimension` subclasses of [Dim] Table 1 (`UnitSpeed`, `UnitVolume`, ...),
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
  `NSSecureCoding` and `Sendable`. The conversion to the base unit is coefficient times value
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
- The pages write the coefficients as decimal text; whether the stored `Double` is the nearest
  double of that text is open (see "Unspecified about the units").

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
  that is `isEqual` to `UnitLength.meters` (`unit_base_unit_subclass`); since `isEqual` needs the
  same class, that object is of class `UnitLength`, not the subclass. A unit of such a subclass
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
  `units_table_temperature`).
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
- `Dimension.baseUnit()` called on `Dimension` itself: whether it returns (and then its symbol)
  or ends the process; a process that ends gets no golden, so only the returning case can be
  recorded.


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
  (`converted_nonfinite`); 2 km converted to `UnitMass.grams` as a `Measurement<Dimension>` gives
  2000000 g, through the base amount 2000 (`converted_other_dimension`).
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

Equality of plain units across classes, copy identity and `baseUnit()` of the other unit
subclasses return a value and are recorded: `equal_plain_unit_class`,
`equal_plain_unit_measurement`, `unit_copy_identity`, `nsmeasurement_copy_identity`,
`unit_base_unit_subclass_mass`, `_duration`, `_temperature`, `unit_subclass_convert_mass`,
`_duration`, `_temperature`.

## Probes

179 probes: 148 public and 31 holdout (17.3%). Every member and operator of `Measurement` has
one compile probe (`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under
`compileProbe`) and at least three behavior probes (normal, boundary, interaction). The nine
class entries (`Unit`, `Dimension`, the unit classes, the converters, `NSMeasurement`) and the
`Sendable` and `ReferenceConvertible` conformances have only their compile probe; their behavior
belongs to their own areas. The holdout repeats the main groups with other units and amounts. A
compile probe records one value because a probe that records nothing stops the run;
`compile_unit` records that the key path to `unit` is not writable, which is how
a probe can tell `let` from `var`. `compile_less` and `compile_equal` bind the operators to a
function type with two different unit types, which only the two-parameter generic form accepts.

No probe depends on the locale, the time zone, the clock, or the file system.

## Declarations

`Foundation/Measurement` is listed in `conformance/TARGET_AREAS.txt`. The code is in
`ThirdParty/swift-overlay/Sources/Foundation/Measurement.swift` (the struct, its operators and
conformances, and the `_ObjectiveCBridgeable` requirements) and, in
`Sources/Foundation/Measurement/`, `Units.swift` (`Unit`,
`Dimension`, the converters, the four unit classes) and `NSMeasurement.swift`. Everything is
implemented except `init?(coder:)` of every class, which is `nashiUnimplemented`. The classes carry the Objective-C names of the pages'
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
