# Predicate

The public oracle probes cover integer comparisons, collection emptiness,
optional array membership using optional chaining and nil coalescing,
localized standard search and ternary conditionals. The app-shaped probes also
cover property access, equality against a captured String, and an explicit
`if`/`else` with `return` in both branches. That conditional checks `isEmpty` on
a captured String and returns either literal `true` or localized standard
search of an input property using the captured needle. The captured optional
array probes cover both explicit `flatMap` with `contains(input.code)` and
named-parameter optional chaining (`country in captured?.contains(country.code)`),
comparing the optional result with `true`. Localized search also has public
StringProtocol probes in Foundation/String. Other current locales are outside
that oracle coverage.

## Expressions without public oracle coverage

The vendored swift-foundation macro and evaluator supply the following families.
Their behavior on the target has not been verified against the simulator by
public Foundation/Predicate probes.

- Logical conjunction (`&&`), disjunction (`||`) and negation (`!`).
- Nested member access.
- Optional bindings (`if let`), `flatMap` beyond the captured-array membership
  form, nil literals and force unwraps.
- Arithmetic, including unary minus, division and remainder, and closed and
  half-open ranges.
- Sequence `contains(where:)`, `starts(with:)`, `allSatisfy`, `filter`, `min`
  and `max`.
- Collection and dictionary subscripts, including the default-value subscript.
- Type checks and casts, regular-expression matching, and nested `Expression`
  evaluation.
- Predicate archiving and descriptions.

The target unit-test program also exercises conjunction, which still has no
corresponding oracle result in this area.

The probe author reports that the oracle macro rejects
`captured?.contains($0.code) == true` when the optional array is captured and
its membership argument accesses the predicate input. The compiler recommends
explicit `flatMap(_:)`. The repaired public probe has a golden for that form,
including missing, empty, matching and nonmatching captures. The shorthand optional
chaining form has no evaluation golden because the oracle compiler rejects it.
The named-parameter form `country in captured?.contains(country.code) == true`
has its own oracle golden in `captured_optional_codes_named_input`, recording
false, false, true and false for nil, empty, matching and nonmatching captures.
The target unit-test program also checks those cases.

## Unavailable on the target

The framework-mode macro accepts `localizedCompare(_:)` and
`caseInsensitiveCompare(_:)`, but their expression builders are gated by
`FOUNDATION_FRAMEWORK` in the vendored value-type sources. Predicates using
these calls therefore fail to compile. Nested `Predicate.evaluate(_:)` within
another predicate likewise lacks its framework-only expression builder.
Conversion to NSPredicate is also gated by the framework build and is unavailable.
