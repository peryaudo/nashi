# Predicate

Beyond the first-app expressions, arithmetic, ranges, sequence filtering and
aggregation, subscripts, casts, regex, force unwraps, nested predicate evaluation,
localizedCompare and caseInsensitiveCompare, predicate archiving, descriptions,
and NSPredicate conversion have not been verified against the simulator. The
vendored swift-foundation sources supply many of these expressions already.

The public oracle probes cover comparisons, collection emptiness, optional
array membership, localized search and conditionals. Localized search also has
public StringProtocol probes in Foundation/String. Other current locales are
not covered by those probes.
