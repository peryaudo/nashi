# Predicate

The public oracle probes cover integer comparisons, collection emptiness,
optional array membership using optional chaining and nil coalescing,
localized standard search and ternary conditionals. Localized search also has
public StringProtocol probes in Foundation/String. Other current locales are
outside that oracle coverage.

## Expressions without public oracle coverage

The vendored swift-foundation macro and evaluator supply the following families.
Their behavior on the target has not been verified against the simulator by
public Foundation/Predicate probes.

- Logical conjunction (`&&`), disjunction (`||`) and negation (`!`).
- Property key paths on the predicate input and nested member access.
- Optional bindings (`if let`), `flatMap`, nil literals and force unwraps.
- The `if`/`else` conditional form (the oracle probe uses a ternary).
- Arithmetic, including unary minus, division and remainder, and closed and
  half-open ranges.
- Sequence `contains(where:)`, `starts(with:)`, `allSatisfy`, `filter`, `min`
  and `max`.
- Collection and dictionary subscripts, including the default-value subscript.
- Type checks and casts, regular-expression matching, and nested `Expression`
  evaluation.
- Predicate archiving and descriptions.

The target unit-test program exercises conjunction, property access and the
`if`/`else` form with local assertions. Those assertions have no corresponding
oracle results in this area.

## Unavailable on the target

The framework-mode macro accepts `localizedCompare(_:)` and
`caseInsensitiveCompare(_:)`, but their expression builders are gated by
`FOUNDATION_FRAMEWORK` in the vendored value-type sources. Predicates using
these calls therefore fail to compile. Nested `Predicate.evaluate(_:)` within
another predicate likewise lacks its framework-only expression builder.
Conversion to NSPredicate is also gated by the framework build and is unavailable.
