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

## First-app expression forms

The public probes below use struct inputs with String and optional-array
properties, and capture values outside the predicate closure.

- `captured_search_if_else` evaluates the explicit `if`/`else` statement with
  `return true` when the captured search term is empty and
  `return $0.name.localizedStandardContains(captured)` otherwise. The same
  four struct names (`Café`, `CAFETERIA`, `Tea`, and the empty string) are
  evaluated for both an empty capture and `cafe`. The oracle records
  `[true, true, true, true]` for the empty capture and
  `[true, true, false, false]` for `cafe`.
  The localized operation uses the standing locale described above.
- `captured_code_equal` evaluates `$0.code == captured` with the captured
  string `AB` and struct codes `AB`, `ab`, `ABC`, and the empty string. The
  oracle records `[true, false, false, false]`.
- `captured_optional_codes_contains` evaluates
  `captured.flatMap { codes in codes.contains(input.code) } == true` with
  the struct code `AB` and captured
  optional arrays nil, empty, `["CD", "AB"]`, and `["CD", "ab"]`. The
  golden records false for the missing and empty captured arrays, true for
  the matching array, and false for the nonmatching array. This demonstrates
  comparison of the optional membership result with `true`.
  The probe author reports that the original form
  `captured?.contains($0.code) == true` did not build on the oracle. The
  recorded compiler diagnostic rejects optional chaining in that position
  and directs the caller to use `flatMap(_:)` explicitly, as this probe does.
  The golden records evaluation of the explicit `flatMap` form.

## Named-parameter form awaiting oracle answer

`captured_optional_codes_named_input` asks whether the oracle accepts
`#Predicate<Country> { country in captured?.contains(country.code) == true }`
and, if so, what it evaluates for code `AB` and captures nil, empty,
`["CD", "AB"]`, and `["CD", "ab"]`. A target smoke test produced false,
false, true and false for those four cases. The earlier oracle diagnostic
concerns the shorthand `$0` form, and the existing golden concerns explicit
`flatMap`. The named-parameter form awaits its own oracle answer.

## Not probed

Other expression families and conversions awaiting coverage are listed in
`docs/known-gaps/Foundation/Predicate.md`.
