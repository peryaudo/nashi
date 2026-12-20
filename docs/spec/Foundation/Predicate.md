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
be evaluated with inputs. Nashi builds the pinned swift-foundation FoundationMacros library in framework
mode with the matching official Swift toolchain and uses the vendored expression evaluator
(ADR-0265).

## Answered by the oracle

- `comparisons` records the ordinary six integer comparison results below, at
  and above 5. Equality is true only at 5, inequality only away from 5, and the
  inclusive order comparisons include 5.
- `isEmpty` records true for the empty array and false for both populated arrays.
- `optional_array_contains` records false for nil, an empty array and an array
  without 3, and true for both arrays containing 3.
- `localized_search` records matches of `cafe` in `cafeteria`, `CAFE`, `café`
  and `CAFÉ`, and no match in `tea` or the empty string.
  `localized_search_empty_needle` records false for `""`, `café` and `abc`
  with an empty needle. The expression uses StringProtocol's localized search method
  and the standing locale described in Foundation/Locale (en_US_POSIX, English, UTC).
- `conditional` records true for -6 and 6, and false for -5, -1, 0 and 5,
  corresponding to the selected comparison in each ternary branch.

## First-app expression forms awaiting oracle answers

The public probes below use struct inputs with String and optional-array
properties, and capture values outside the predicate closure. The existing
oracle answers above concern different expression forms. Record the answers
here after the next oracle run.

- `captured_search_if_else` evaluates the explicit `if`/`else` statement with
  `return true` when the captured search term is empty and
  `return $0.name.localizedStandardContains(captured)` otherwise. The same
  four struct names (`Café`, `CAFETERIA`, `Tea`, and the empty string) are
  evaluated for both an empty capture and `cafe`. The results distinguish
  the unconditional empty-capture branch from the localized search branch.
  The localized operation uses the standing locale described above.
- `captured_code_equal` evaluates `$0.code == captured` with the captured
  string `AB` and struct codes `AB`, `ab`, `ABC`, and the empty string. The
  results distinguish an exact match from unequal strings.
- `captured_optional_codes_contains` evaluates
  `captured?.contains($0.code) == true` with the struct code `AB` and captured
  optional arrays nil, empty, `["CD", "AB"]`, and `["CD", "ab"]`. The
  separately recorded results distinguish missing, empty, matching, and
  nonmatching captured arrays.

## Not probed

Other expression families and conversions awaiting coverage are listed in
`docs/known-gaps/Foundation/Predicate.md`.
