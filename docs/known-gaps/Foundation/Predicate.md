# Predicate

Beyond the first-app expressions, arithmetic, ranges, sequence filtering and
aggregation, subscripts, casts, regex, force unwraps, nested predicate evaluation,
localizedCompare and caseInsensitiveCompare, predicate archiving, descriptions,
and NSPredicate conversion have not been verified against the simulator. The
vendored swift-foundation sources supply many of these expressions already.

The public area now asks the oracle about comparisons, collection emptiness,
optional array membership, localized search and conditionals. The oracle results
and target regression checks are pending.

`localizedStandardContains(_:)` is now in the Foundation/String inventory,
with a compile probe and direct behavior probes. The target still needs to
provide that API before the closure of a `#Predicate` using it can type-check.
