<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Predicate

## Scope and sources

The existing Predicate type inventory is in Foundation/TypeIndex. This area
covers the first app's use of the public `#Predicate` macro and evaluation of
its resulting `Predicate` values. See Apple's API pages:

- https://developer.apple.com/documentation/foundation/predicate
- https://developer.apple.com/documentation/foundation/predicate/evaluate(_:)
- https://developer.apple.com/documentation/swift/stringprotocol/localizedstandardcontains(_:)

The macro takes Swift expressions in a closure and the resulting predicate can
be evaluated with inputs. The following probes ask the simulator for the
results. No oracle answers have been collected for this area yet.

## Unspecified, confirm with probes

- `comparisons` checks equality, inequality and all four ordering relations
  below, at and above a threshold.
- `isEmpty` checks empty and populated collections.
- `optional_array_contains` checks membership with a nil-coalescing fallback,
  including absent, empty, matching and nonmatching arrays.
- `localized_search` checks ordinary matches, case differences, accent
  differences, and nonmatches. `localized_search_empty_needle` checks empty
  needles in empty and populated strings. The localized operation uses the
  standing process locale described in Foundation/Locale (en_US_POSIX,
  English, UTC). The probes do not change any process-wide settings.
- `conditional` exercises both sides of a ternary, with successful and
  unsuccessful comparisons in each branch.

The holdout set covers conditional selection, integer comparisons and optional
array membership with other inputs. The remaining expression families and conversions awaiting
coverage are listed in `docs/known-gaps/Foundation/Predicate.md`.
