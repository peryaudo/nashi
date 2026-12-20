# Predicate

Beyond the first-app expressions, arithmetic, ranges, sequence filtering and
aggregation, subscripts, casts, regex, force unwraps, nested predicate evaluation,
localizedCompare and caseInsensitiveCompare, predicate archiving, descriptions,
and NSPredicate conversion have not been verified against the simulator. The
vendored swift-foundation sources supply many of these expressions already.

The new public area has no probe or golden at the start of this implementation.
The target test exercises the macro compiler and runtime evaluator. Oracle
coverage is needed for the same expressions, including nil, empty and nonempty
optional arrays, true and false conditional branches, and localized search
with case, accents, an empty needle and nonmatching strings.

`#Predicate` containing `localizedStandardContains(_:)` cannot yet compile.
The expression builder and evaluator work, but the compiler must type-check
its closure before expanding it. `StringProtocol.localizedStandardContains(_:)`
is absent from the public API inventory and must be declared in Foundation/String
before this macro form can be tested. The target test exercises the upstream
expression builder directly in the meantime.
