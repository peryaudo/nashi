<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSRegularExpression

Spec memo for `NSRegularExpression` and the part of `NSTextCheckingResult` that regular
expressions use: creating an expression and the error of a malformed pattern, the seven
`Options`, the matching methods (`enumerateMatches`, `matches`, `firstMatch`, `numberOfMatches`,
`rangeOfFirstMatch`) with their `MatchingOptions` and `MatchingFlags`, capture groups by number
and by name, the replace methods and the template syntax, `escapedPattern(for:)` and
`escapedTemplate(for:)` (PROMPT.md §7.6 steps 2 and 3; ADR-0142). Every statement under
"Documented behavior" is an own-words summary of the cited page; nothing is quoted. Statements
marked [CL] come from Apple's official OSS (swift-corelibs-foundation) and say what that
implementation does, which is not necessarily what iOS does; each such point is also an item
under "Unspecified". The items under
"Unspecified" are the questions as they were put before the oracle run; "Answers of the oracle
run" and "Ended the process" hold what it showed where a probe could not record it.

## Sources

- The class, its overview, the syntax tables (metacharacters, operators, template, flags), the
  notes on thread safety and performance:
  https://developer.apple.com/documentation/foundation/nsregularexpression
- Creating and reading back: .../nsregularexpression/init(pattern:options:),
  .../nsregularexpression/pattern, .../nsregularexpression/options-swift.property,
  .../nsregularexpression/numberofcapturegroups, .../nsregularexpression/init(coder:)
- Matching: .../nsregularexpression/enumeratematches(in:options:range:using:),
  .../nsregularexpression/matches(in:options:range:),
  .../nsregularexpression/firstmatch(in:options:range:),
  .../nsregularexpression/numberofmatches(in:options:range:),
  .../nsregularexpression/rangeoffirstmatch(in:options:range:)
- Replacing: .../nsregularexpression/stringbyreplacingmatches(in:options:range:withtemplate:),
  .../nsregularexpression/replacematches(in:options:range:withtemplate:),
  .../nsregularexpression/replacementstring(for:in:offset:template:)
- Escaping: .../nsregularexpression/escapedpattern(for:), .../nsregularexpression/escapedtemplate(for:)
- The option sets, each with the pages of its constants and of `init(rawValue:)`:
  .../nsregularexpression/options-swift.struct, .../nsregularexpression/matchingoptions,
  .../nsregularexpression/matchingflags
- The result: https://developer.apple.com/documentation/foundation/nstextcheckingresult,
  .../nstextcheckingresult/range, .../nstextcheckingresult/resulttype,
  .../nstextcheckingresult/numberofranges, .../nstextcheckingresult/range(at:),
  .../nstextcheckingresult/range(withname:), .../nstextcheckingresult/regularexpression,
  .../nstextcheckingresult/regularexpressioncheckingresult(ranges:count:regularexpression:),
  .../nstextcheckingresult/adjustingranges(offset:), .../nstextcheckingresult/init(coder:),
  .../nstextcheckingresult/checkingtype with the pages of its sixteen constants and
  `init(rawValue:)`
- The ICU regular expression syntax the class page points to:
  https://unicode-org.github.io/icu/userguide/strings/regexp.html (linked from the class page;
  used only for what the class page defers to ICU)
- [CL] Apple's swift-corelibs-foundation at the tag `swift-6.4.3-RELEASE` (the tag of
  `ThirdParty/swift-corelibs-foundation/VERSION`):
  https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/NSRegularExpression.swift,
  .../Sources/Foundation/NSTextCheckingResult.swift,
  .../Sources/CoreFoundation/CFRegularExpression.c

(`...` stands for `https://developer.apple.com/documentation/foundation` in the first lists and
for the repository's tag URL in the last.) The pinned target is iOS 26.2; availability below is
what the pages state.

## Scope

### The declarations

`api-docs/Foundation.json` holds 129 entries of the area:

- `NSRegularExpression` (moved here from `Foundation/TypeIndex`), its eleven conformances
  (`CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`,
  `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sendable`,
  `SendableMetatype`; it inherits from `NSObject`, and `NSDataDetector` inherits from it), its
  fifteen documented members, and the three requirements of its protocols that the class
  implements (`copy(with:)`, `encode(with:)`, `supportsSecureCoding`).
- `NSRegularExpression.Options`, `.MatchingOptions` and `.MatchingFlags`: each a structure with
  eight conformances (`BitwiseCopyable`, `Equatable`, `ExpressibleByArrayLiteral`, `OptionSet`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`, `SetAlgebra`), `init(rawValue: UInt)`,
  `rawValue`, and its constants (seven, five, five).
- `NSTextCheckingResult` (moved here from `Foundation/TypeIndex`), its nine conformances (those
  of `NSRegularExpression` without `Sendable` and `SendableMetatype`), the members regular
  expressions use (`range`, `resultType`, `numberOfRanges`, `range(at:)`, `range(withName:)`,
  `regularExpression`, `regularExpressionCheckingResult(ranges:count:regularExpression:)`,
  `adjustingRanges(offset:)`, `init(coder:)`) and the three protocol requirements.
- `NSTextCheckingResult.CheckingType` with its eight conformances, `init(rawValue: UInt64)`,
  `rawValue`, its thirteen kinds and the three unions `allCustomTypes`, `allSystemTypes`,
  `allTypes` (iOS 8.0). The whole structure is here because `resultType` answers it.

Availability: the class, its creation members, `pattern`, `options`, `numberOfCaptureGroups`,
`escapedPattern(for:)` and `init(coder:)` are from iOS 4.0; the matching, replacing and
`escapedTemplate(for:)` pages and the three option sets say iOS 2.0, earlier than the class.
On the result, `range(withName:)` is from iOS 11.0 and `adjustingRanges(offset:)` from 5.0; the
rest from 4.0. `CheckingType.regularExpression`, `.phoneNumber` and `.transitInformation` are
from 4.0, the other ten kinds from 2.0. No member of the area is deprecated.

### What Nashi declares

The two classes and four option sets are implemented in
`Sources/Foundation/RegularExpression/`. The expressions hold a compiled pattern on
the pinned ICU, and each search uses a separate matcher. Regular expression results
hold the expression and a snapshot of the UTF-16 capture ranges.

### Not in this area

On `NSTextCheckingResult`'s page but for the data detector and the text checker, left to a later
area: the factories `linkCheckingResult`, `addressCheckingResult`,
`transitInformationCheckingResult`, `phoneNumberCheckingResult`, the two `dateCheckingResult`,
`dashCheckingResult`, `quoteCheckingResult`, `replacementCheckingResult`, `spellCheckingResult`,
the two `correctionCheckingResult`, `orthographyCheckingResult`, `grammarCheckingResult`; the
properties `url`, `addressComponents`, `components`, `phoneNumber`, `date`, `duration`,
`timeZone`, `replacementString`, `alternativeStrings`, `orthography`, `grammarDetails`;
`NSTextCheckingKey`, the key constant groups, `NSTextCheckingTypes` and the anonymous constants
(`.../1476845-anonymous`). Also elsewhere: `NSDataDetector`, the `.regularExpression` option of
`NSString` and `String` searching (`Foundation/NSString`, `Foundation/String`), and Swift's own
`Regex`, which is the standard library's.

## Documented behavior

### Creating

- `init(pattern:options:)` compiles the pattern with the options and throws when it cannot
  (the Objective-C method answers nil with an error; Swift imports it as a throwing initializer).
  The page names neither the error's domain, code nor user info (E1).
- [CL] corelibs throws an `NSError` of domain `NSCocoaErrorDomain`, code 2048
  (`NSFormattingError`), with the user-info key `NSInvalidValue` holding the pattern, for every
  failure alike; with `ignoreMetacharacters` it compiles the escaped pattern (see escaping).
- The syntax is ICU's (class page, with its four tables). Points from the tables that probes
  test: `\w` is letters of the categories Ll, Lu, Lt, Lo and digits Nd; `\s` is tab, line feed,
  form feed, carriage return and the Z categories; `\d` is category Nd; `\b` outside a set is
  the boundary between `\w` and `\W` with combining marks ignored, inside a set it is backspace;
  `\x{h...}` takes one to six hex digits, `\U` exactly eight; `\0ooo` is octal up to `\0377`;
  a back reference `\n` must name an existing group; look-behind must have bounded length;
  `(?ismwx-ismwx)` and `(?ismwx-ismwx:...)` switch the flags inside the pattern; the
  quantifiers have greedy, lazy (`?`) and possessive (`+`) forms.
- `pattern` is the pattern; `options` the options given at creation; `numberOfCaptureGroups`
  the number of capture groups, which bounds `$n` in templates and fixes how many ranges each
  result has. Reading a result's range at an index above the number of groups raises an
  exception (numberofcapturegroups).

### The options

- `caseInsensitive` (flag `i`): letters match regardless of case.
- `allowCommentsAndWhitespace` (`x`): white space and `#` comments in the pattern are ignored.
- `ignoreMetacharacters`: the whole pattern is a literal string.
- `dotMatchesLineSeparators` (`s`): `.` also matches a line terminator; a carriage return
  followed by a line feed counts as one terminator and is matched by one `.`.
- `anchorsMatchLines` (`m`): `^` and `$` also match at the start and end of each line, not only
  of the input.
- `useUnixLineSeparators`: only line feed is a line separator; otherwise all the standard ones
  are.
- `useUnicodeWordBoundaries` (`w`): `\b` uses the word boundaries of UAX #29 instead of the
  simple word/non-word classification; the class page warns that the two differ much in runs of
  spaces and other non-word characters.
- No page gives a raw value. [CL] corelibs uses bits 0 to 6 in the order listed above.

### Matching

- `enumerateMatches(in:options:range:using:)` is the method the others are built on and the one a
  subclass overrides. Without the reporting options the block is called once per match, with a
  non-nil result and flags; the block stops the enumeration by storing `true` through `stop`,
  and should only ever store `true`.
- `reportProgress`: the block is also called now and then during a long match with a nil result
  and the `progress` flag. `reportCompletion`: the block is called once after matching ends,
  with a nil result, the `completed` flag and any of `hitEnd`, `requiredEnd`, `internalError`
  that apply. The two options act only in `enumerateMatches`.
- `hitEnd`: the match operation reached the end of the search range. `requiredEnd`: the current
  match depended on where the search range ends. `internalError`: matching failed for an
  internal reason (such as a pattern needing exponential memory) before the whole range was
  examined.
- `anchored`: only matches at the start of the search range. `withTransparentBounds`: matching
  may look at text outside the search range (word boundaries, look-around).
  `withoutAnchoringBounds`: `^` and `$` do not match at the ends of the search range, only at
  the ends of the whole string. The last two do nothing when the range is the whole string.
  The enumerate page says these three may apply to every match and replace method.
- `matches` answers every match as an array, `firstMatch` the first or nil, `numberOfMatches`
  the count, `rangeOfFirstMatch` the first match's range or `{NSNotFound, 0}` when there is none;
  each is a convenience over `enumerateMatches`. The class page notes that a match may have
  zero length, so comparing with `{NSNotFound, 0}` is the reliable test of "no match".
- Ranges and lengths are in UTF-16 code units (`NSRange` over the string as `NSString`).
- The instance is immutable and safe to use on several threads at once; the string must not
  change during a match, from another thread or from the block.
- [CL] corelibs: `matches`, `firstMatch`, `numberOfMatches`, `rangeOfFirstMatch` remove the two
  reporting options; each match call of the block carries the `hitEnd`/`requiredEnd` flags of
  that match; the completion call is skipped when the block stopped; with `anchored`, a match
  must begin where the previous one ended (so contiguous matches all count).

### The result

- `range` is the overall range and is always present; `range(at: 0)` equals it; `range(at: i)`
  for `i` in 1 to `numberOfRanges - 1` is the range of group `i`, `{NSNotFound, 0}` when the
  group did not take part in the match. A result has at least one range.
- `resultType` is `.regularExpression` for the results of a plain `NSRegularExpression`.
- `regularExpressionCheckingResult(ranges:count:regularExpression:)` makes a result of type
  `.regularExpression` from a C array of `count` ranges, the first being the overall range.
- `regularExpression` is the expression of the result (declared `@NSCopying`).
- `adjustingRanges(offset:)` answers a new result whose ranges are moved by `offset`.
- `range(withName:)` (iOS 11) has no description on its page; by its name it answers the range of
  the named group. [CL] corelibs answers `{NSNotFound, 0}` for a name the pattern lacks.
- `CheckingType` is an option set of `UInt64`; its pages give no raw values. [CL] corelibs
  gives `regularExpression` bit 10 and also `correction` bit 10, which cannot both be iOS's
  (R4).

### Templates

- In a template `$n` is replaced by the text of group `n` (`$0` the whole match). A `$` not
  followed by a digit is itself. Digits beyond those needed to write the number of groups are
  ordinary characters. A backslash makes the next character literal; it is needed only before
  `$` and `\`, harmless before others.
- `stringByReplacingMatches` answers a new string; `replaceMatches` changes the mutable string in
  place and answers the number of matches. `replacementString(for:in:offset:template:)` expands
  the template for one result taken from `string`, after moving the result by `offset`.
- [CL] corelibs: a `$n` with `n` at least the number of ranges becomes the empty string; a
  group that did not take part gives the empty string; text outside the search range is kept.

### Escaping

- `escapedPattern(for:)` adds a backslash before each character that would be a pattern
  metacharacter, so the result matches the string literally; the page's example turns `(N/A)`
  into `\(N\/A\)` (so `/` is escaped although it is no ICU metacharacter).
- `escapedTemplate(for:)` has the same description and example on its page, although a
  template only gives meaning to `$` and `\`.
- [CL] corelibs uses for both the set `* ? + [ ( ) { } ^ $ | \ . /` and nothing else.

## Means of observation

A probe compiles fixed patterns on fixed strings and prints ranges as `{location, length}`
(with `NSNotFound` printed as the word), counts, strings with their UTF-16 lengths, raw values
of the option sets, and for errors the domain, code, the sorted user-info keys and the value of
each key that is a string. It prints no address: a `description` that holds one is printed with
each `0x` hexadecimal run replaced by `0xX`. A probe whose call may end the process (an index or
range out of bounds, an invalid offset) is a probe of its own and records only whether the
process ended. Patterns that may backtrack heavily run on bounded input under
`harness/limited`.

## Unspecified: confirm with a probe

### K: what the compiler decides (compile probes)

- K1. Whether `NSRegularExpression()` and `NSTextCheckingResult()` compile (inherited `init()`)
  or are refused; if the first compiles, what `pattern` and `numberOfCaptureGroups` of it read.
- K2. Whether `try` is required for `NSRegularExpression(pattern:)` (documented throws) and
  whether `options:` and the matching `options:` may be left out (documented default `[]`).
- K3. Whether `NSTextCheckingResult` is `Sendable` (the page lists no such conformance): a
  probe passing a result to a `@Sendable` closure under Swift 6 mode compiles, warns or is
  refused (the diagnostic is the answer).
- K4. Whether a subclass of `NSRegularExpression` can override `enumerateMatches` and whether
  `matches(in:)` of that subclass calls the override (the page calls it the method to override):
  the probe prints whether the override ran and how many matches `matches` answered.
- K5. Whether `stringByReplacingMatches` and `replaceMatches` call a subclass's override of
  `replacementString(for:in:offset:template:)`, and if so how often, in what order, and with
  which match range, `offset`, template and `string`. Forward calls with an accumulating
  offset and the text as edited so far, and calls with offset 0 and the original string (in
  either order), record different logs for two matches of lengths other than the
  replacements' (`k4_override_replacement_string`).

### E: the error of a malformed pattern

- E1. For each of these patterns, whether creation throws, and if so the error's domain, code,
  the sorted user-info keys and the string values: `(`, `)`, `[`, `[a`, `*`, `a{2,1}`, `\`,
  `a**`, `(?<n>a)(?<n>b)`, `\k<x>`, `\2` with one group, `(?<=a*)b`, `\p{Bogus}`,
  `\N{NO SUCH NAME}`, `\x{110000}`, `\U00110000`, `(?z)`, `[z-a]`. The answers tell apart: one
  code for all (corelibs: 2048) or a code per ICU error; a user-info holding the pattern under
  `NSInvalidValue` or other keys; and the `localizedDescription`, recorded whole. If code or text
  differ by ICU error, the domain of ICU's regular expression errors must be recorded whole
  (R68): one pattern per error ICU defines for patterns, not a sample.
- E2. Whether the empty pattern `""` compiles, and what `numberOfMatches` it answers on `"abc"`
  (an empty match at each of the 4 positions, or another count).
- E3. Whether undefined option bits (`Options(rawValue: 1 << 7)`, `1 << 31`) are refused, and
  whether `options.rawValue` reads them back.
- E4. Whether a malformed pattern with `ignoreMetacharacters` (`(`) compiles (documented: it is
  a literal) and matches `"a(b"` at `{1, 1}`.
- E5. What `description` and `localizedFailureReason` of the error of a malformed pattern read
  (`e5_error_description_open_paren`, `e5_error_description_lone_star`): the reason is nil or a
  text, and the description repeats the localized text and the user info or not.
- E6. What `localizedDescription`, `localizedFailureReason` and `description` of an `NSError`
  made with `NSCocoaErrorDomain`, code 2048 and a numeric `NSInvalidValue` read: the number is
  put into the text (`e6_invalid_value_integer` with 1234567, which also tells grouped digits
  from plain ones; `e6_invalid_value_double` with 2.5) or the text is one that names no value.
  Values whose spelling the integer and the fraction do not settle: a boxed `true`
  (`e6_invalid_value_boolean`: `1`, `true` or no value), `UInt64.max`
  (`e6_invalid_value_large_unsigned`: unsigned digits, a signed reading or a rounded form), NaN
  (`e6_invalid_value_nan`) and each infinity (`e6_invalid_value_infinity`,
  `e6_invalid_value_negative_infinity`: the spelling, such as `nan`, `inf`, `+∞` or a word).
  Whether a value given unboxed reads as its `NSNumber` box does: an infinity and NaN given as
  `Double` (`e6_native_value_infinity`, `e6_native_value_negative_infinity`,
  `e6_native_value_nan`), `true` (`e6_native_value_boolean`), `Int.min`
  (`e6_native_value_integer_min`) and `Float(0.1)` (`e6_native_value_float`: `0.1` or the
  digits of the widened `Double`).
  Floating values whose spelling 2.5 and `Float(0.1)` do not settle, each native and boxed
  under code 2048: integral ones (`e6_value_double_integral`: `2.0`, `-0.0` and `Float(2)`;
  `2`, `2.0`, `-0` or `0` tell a `%g`-like rendering from one that keeps the fraction), large ones
  (`e6_value_double_large`: 1e15, 1e16 and 1e20; all digits or an exponent, and where it starts)
  and small ones (`e6_value_double_small`: 0.1, 1e-4, 1e-5 and 1e-7; `1e-07` or
  `9.999999999999999e-08` tells the shortest digits from 16 or 17 significant ones). The values
  are samples of a rendering rule, not a domain recorded whole.
  Where integral doubles stop reading as integers, between the sampled `1e16` and `1e20` and at
  the signed 64-bit limits, each native and boxed under code 2048: `1e17`, `1e18` and `1e19`
  (`e6_value_double_decades`), `2^63` with its adjacent doubles (`e6_value_double_int64_max`)
  and `-2^63` with its adjacent doubles (`e6_value_double_int64_min`). All digits or an exponent
  in either spelling tells a change at 17 digits from one at the integer conversion limit.
  Positive zero as `Double` and `Float` (`e6_value_positive_zero`: `0` or `0.0` in user info;
  negative zero reads there as `0.0`).
  The integral doubles of 17 digits between the sampled `1e16` and `1e17`, each native and boxed
  under code 2048 (`e6_value_double_seventeen_digits`: the next double above `1e16`, `2^54`,
  `5e16`, the next double below `1e17`, and both ends negated). All digits
  (`10000000000000002`) or an exponent (`1.0000000000000002E+16`) tells where the localized
  text changes its notation.
  How many significant digits the localized text keeps for a fraction and for a `Float`, each
  native and boxed under code 2048. `e6_value_double_fraction_digits` gives the doubles next to
  1, `0.1 + 0.2`, the square root of 2, `1.0 / 3.0`, the double above 100 negated and the one
  above `1e-5`: `1.0000000000000002` or `1` for the double above 1 tells the shortest
  round-trip digits from 16 significant ones. `e6_value_float_fraction_digits` and
  `e6_value_float_large` give Floats such as `Float(1) / 3` and
  `Float(2).squareRoot() * 1e17`: `0.3333333`, `0.33333334`, `0.333333343` or the widened
  double's digits tell 7, shortest, 9 and 16 digits apart, and `10000000` or `1E+07` for
  `Float(1e7)` shows where a Float turns to an exponent.
  Where a `Float` leaves fixed digits, between the sampled `1e7` (`10000000`) and `2^24`
  (exponent form), each native and boxed under code 2048: `e6_value_float_cutoff` gives the
  Floats immediately below and above `1e7` and the negatives of `1e7` and of the one above;
  `e6_value_float_above_cutoff` gives integral Floats from 10000010 to 16777215. `10000001`
  or `1E+07` for the Float above `1e7` tells a later cutoff from one at `10^7`.
  How the localized text rounds a `Double` next to a whole number, each native and boxed under
  code 2048: the neighbors of 2 and 10 and their negatives (`e6_value_double_whole_neighbors`),
  neighbors of `1e6`, `1e15` and `1e16` (`e6_value_double_whole_neighbors_large`) and Doubles
  2 to 64 units in the last place above 3 (`e6_value_double_whole_distance`). Near large whole
  numbers, Doubles 2, 4 and 8 units on either side of `1e15`
  (`e6_value_double_whole_distance_1e15`) and 1, 2, 4 and 8 units on either side of `5e15`,
  where one unit is 1 (`e6_value_double_whole_distance_5e15`), tell a rule about immediate
  neighbors from a precision rule. The whole number
  alone, 16 significant digits or an exponent tell rounding to 15 or 16 significant digits
  from a rule of another kind.
- E7. Whether the user-info spellings of E6 apply across keys, codes and domains.
  What `description` reads for a
  Boolean, an infinite `Double` and a fractional `Float`, each native and as an `NSNumber` box,
  under another key at code 2048 (`e7_other_key_boolean`, `e7_other_key_infinity`,
  `e7_other_key_float`), under `NSInvalidValue` at code 2049 (`e7_other_code_boolean`,
  `e7_other_code_infinity`, `e7_other_code_float`) and under `NSInvalidValue` in a custom domain
  (`e7_custom_domain_boolean`, `e7_custom_domain_infinity`, `e7_custom_domain_float`). `true`,
  `+infinity` and `0.10000000149011612` would tell the spellings of E6 from others such as `1`,
  `inf` and `0.1`.
  Under another key at code 2048, the same readings of `description` for the doubles at and next
  to `2^63` (`e7_other_key_int64_max`) and `-2^63` (`e7_other_key_int64_min`) and for zero of
  either sign (`e7_other_key_zero`).

### C: creating and reading back

- C1. `pattern` of an expression made with `ignoreMetacharacters`: the given pattern or the
  escaped one.
- C2. `numberOfCaptureGroups` of `(a)(?:b)(?<n>c)(?=d)` (documented groups: 2 capturing) and of
  `(a)` with `ignoreMetacharacters` (0 expected).
- C3. `isEqual` and `hash` of two expressions with the same pattern and options, with different
  options, with different patterns; whether `copy()` answers the same object (`===`).
- C4. A keyed archive round trip with `NSKeyedArchiver`/`NSKeyedUnarchiver`: whether it
  succeeds, `pattern` and `options` of the decoded object, and the archive's keys for the two
  values ([CL] `NSPattern`, `NSOptions`).
- C5. `description` of an expression of pattern `a(b)` and options `caseInsensitive`, with the
  address masked (whether it shows the pattern and the options' raw value).

### O: each option on fixed inputs

- O1. `caseInsensitive`: `numberOfMatches` of `"ß"` in `"SS"` and of `"SS"` in `"ß"`; of `"i"` in
  `"İ"` and `"ı"`; of `"ǅ"` in `"ǆ"` and `"Ǆ"`; of `"[a-z]"` in `"K"` (Kelvin sign U+212A).
- O2. `allowCommentsAndWhitespace`: matches of `"a b # c\nd"` in `"abd"` and `"ab d"`; whether
  `"[ ]"` still matches a space; whether `"\ "` matches a space.
- O3. `dotMatchesLineSeparators`: ranges of `"a.b"` in `"a\nb"`, `"a\rb"`, `"a\u{2028}b"`,
  `"a\u{85}b"`, and of `"a.b"` in `"a\r\nb"` (documented: one `.` takes the pair), each with and
  without the option.
- O4. `anchorsMatchLines`: the ranges of `"^\w+$"` in `"ab\ncd\r\nef\u{2028}gh"`, with and
  without the option and with `useUnixLineSeparators` added.
- O5. `useUnixLineSeparators`: whether `"$"` with `anchorsMatchLines` matches before `\r`, before
  `\u{2028}`, and whether `.` matches `\r` (ranges printed).
- O6. `useUnicodeWordBoundaries`: the ranges of `"\b\w+\b"` and the positions where `"\b"` alone
  matches, in `"can't stop"`, `"3.14"`, `"a  b"`, `"日本語"`, with and without the option.
- O7. The inline flags: whether `"(?i)a"` equals `caseInsensitive`, whether `"(?-i)a"` turns
  off the option given at creation, and whether `options` reads back unchanged.
- O8. `ignoreMetacharacters` together with an option that could change what a literal pattern
  matches (the options page calls the whole pattern a literal; [CL] corelibs compiles the
  escaped pattern, escaping neither a space nor `#`, and keeps every flag). With
  `allowCommentsAndWhitespace`: `"a b"` on `"ab a b"` (`o8_literal_comments_space`: `{3, 3}` if
  the space stays literal, `{0, 2}` under the [CL] reading) and `"a#b"` on `"a#b ab"`
  (`o8_literal_comments_hash`: `{0, 3}` if literal, `{0, 1}` and `{4, 1}` if `#` starts a
  comment). With `caseInsensitive`: `"aB.c"` on `"ab.c AB.C aB.c abxc"`
  (`o8_literal_case_insensitive`: `{0, 4}`, `{5, 4}`, `{10, 4}` if case is ignored, only
  `{10, 4}` if not).

### M: matching

- M1. Zero-length matches: the ranges `matches` answers for `"a*"` on `"baaac"`, for `"\b"` on
  `"ab cd"`, for `"(?=a)"` on `"aaa"`, and for `""` on `""`.
- M2. UTF-16: the ranges of `"."` and `"\X"` on `"e\u{301}👍🏽"`, and whether `"."` ever splits a
  surrogate pair; the range of `"b"` in `"😀b"` (`{2, 1}` if in UTF-16).
- M3. The search range: `numberOfMatches` of `"a"` in `"aaaa"` with range `{1, 2}`; and,
  each in its own probe, whether a range past the end (`{0, 5}` on a 4-unit string) or of
  location `NSNotFound` ends the process or answers 0, and the same for `rangeOfFirstMatch`.
- M4. `anchored`: `numberOfMatches` of `"a"` in `"aab"` and in `"aba"` (2 and 1 if contiguous
  matches count, 1 and 1 if only the first); `firstMatch` of `"b"` in `"ab"` with range `{1, 1}`.
  Also the successive attempts after a match: whether `^a` matches once or twice on `"aa"`
  (`m4_anchored_line_start`), and which completion flags follow the zero-length `(?=b)`
  match on `"ba"` with `reportCompletion` (`m4_anchored_reporting_lookahead`).
  And whether completion carries `hitEnd` or only `completed` when no candidate follows a
  nonempty match: `"a"` on `"abb"` with `reportCompletion`
  (`m4_anchored_reporting_after_match`).
  And whether a partial candidate that reaches the end of the range after a match adds
  `hitEnd` to completion (6) or not (2): `"ab"` on `"aba"` with `anchored` and
  `reportCompletion` (`m4_anchored_reporting_partial`).
  Under `anchorsMatchLines`, whether an anchored search can begin anywhere but the start of the
  range, such as after a line terminator (`[{1, 1}]` for `^b` on `"\nb"` if so, empty if not),
  each with and without `useUnixLineSeparators`: a range that begins with a terminator
  (`m4_anchored_lines_leading_terminator`), lines on which only a later one matches or that
  follow each other (`m4_anchored_lines_later_line`), patterns that start with a set
  (`m4_anchored_lines_class`), a literal (`m4_anchored_lines_literal`) or an assertion
  (`m4_anchored_lines_assertion`); and, without the Unix option, ranges that start inside the
  string at or after a terminator (`m4_anchored_lines_range_start`).
- M5. Bounds: `"\bb"` on `"ab"` with range `{1, 1}` with and without `withTransparentBounds`;
  `"(?<=a)b"` likewise; `"^b$"` on `"abc"` with range `{1, 1}` with and without
  `withoutAnchoringBounds`; and the same three on a range that is the whole string (documented:
  no effect).
- M6. `\G`: the ranges of `"\Ga"` on `"aab"` and `"aba"`.
- M7. Groups: `numberOfRanges` and each `range(at:)` of `"(a)|(b)"` on `"b"` (group 1 is
  `{NSNotFound, 0}` by the pages), and of `"(a)?b"` on `"b"`; `range(at:)` with index
  `numberOfRanges` and with −1, each in its own probe (documented exception: whether the
  process ends).
- M8. `rangeOfFirstMatch` of `"x"` on `"abc"` (documented `{NSNotFound, 0}`) and of `"x*"` on
  `"abc"` (`{0, 0}` expected) — and the same `matches` count for both.
- M9. Back references, possessive, atomic and lazy forms (the ranges `matches` answers):
  `"(\w)\1"` on `"aabbc"`, `"a++a"` on `"aaa"` (no match by the operator table), `"(?>a+)a"` on
  `"aaa"` (no match), `"a{2,3}?"` on `"aaaa"`.

### F: the block and its flags

- F1. On `"aXbX"` with `"X"`: the number of block calls, and for each the result's range or nil
  and the flags' raw value, with no option, with `reportCompletion`, with `reportProgress`, and
  with both. Tells apart whether match calls carry `hitEnd`/`requiredEnd` and what the
  completion call's flags are.
- F2. `hitEnd` and `requiredEnd` of the completion call for `"a$"` on `"ba"`, `"ab"` on `"a"`,
  `"a+"` on `"aa"` (whole string) and on `"aab"` with range `{0, 2}`.
- F3. Setting `stop` in the first call with `reportCompletion`: whether the completion call
  still happens (corelibs: no) and the total number of calls.
- F4. Whether `matches`, `firstMatch` and `numberOfMatches` ignore `reportProgress` and
  `reportCompletion` (counts printed with and without them).
- F5. Whether a result kept past the block keeps its ranges (read after the enumeration).

### N: named groups

- N1. `range(withName:)` on `"(?<year>\d{4})-(?<m>\d\d)"` over `"x2024-05"`: the ranges of
  `year` and `m`, and for the name `nope`, whether it answers `{NSNotFound, 0}` or the process
  ends (own probe).
- N2. A named group that did not take part (`"(?<a>x)|(?<b>y)"` on `"y"`): the range of `a`.
- N3. Names that ICU refuses or accepts: whether `(?<1a>x)`, `(?<a_b>x)`, `(?<é>x)` compile
  (E1 rules for the error).
- N4. Templates with names: whether `"${year}"` in a template is expanded or kept literally.

### T: templates and replacing

- T1. `stringByReplacingMatches` of `"(a)(b)?"` on `"xaby a"` with each template: `"$1"`, `"$2"`,
  `"$0$0"`, `"$"`, `"$$1"`, `"\$1"`, `"\\"` (one backslash), `"\"` (a trailing backslash),
  `"\n"` (backslash then `n`), `"$3"` (above the groups), `"$10"` (1 group: `$1` then `0`?).
- T2. With twelve groups, `"$10"` and `"$1x"` and `"$100"`; documented: digits beyond what the
  group count needs are literal.
- T3. `replaceMatches` on an `NSMutableString`: the returned count and the new string, for a
  replacement longer and one shorter than the match, for zero matches (count 0, unchanged), and
  with a search range `{1, 3}` (text outside kept).
- T4. Replacing zero-length matches: `"x*"` with `"-"` on `"abc"` (`"-a-b-c-"` or another).
- T5. `replacementString(for:in:offset:template:)` for the result of `"(b)"` on `"abc"` with
  offset 0 and with offset 1 against the string `"zabc"`, template `"[$1]"`.

### S: escaping

- S1. `escapedPattern(for:)` of each printable ASCII character 0x20 to 0x7E alone, and of tab,
  line feed, `#`, `-`, `é`, `👍`: which get a backslash. The set is a domain no rule generates
  from the pages: record all 95 printable characters whole.
- S2. `escapedTemplate(for:)` of the same characters (same set as S1, or only `$` and `\`).
- S3. That the escaped pattern of `"(N/A)"` reads `\(N\/A\)` (documented), and that
  `NSRegularExpression(pattern: escapedPattern(for: s))` matches `s` whole for
  `s = "a.b*c+?^$[](){}|\\/"`.
- S4. `escapedPattern(for: "")` and `escapedTemplate(for: "")`.

### R: the result object

- R1. The raw values of the sixteen `CheckingType` constants, and `resultType.rawValue` of a
  match: a domain no rule generates; record all sixteen (corelibs' duplicate bit 10 is the case
  in point).
- R2. The raw values of the seven `Options`, five `MatchingOptions` and five `MatchingFlags`:
  record all seventeen.
- R3. Whether `result.regularExpression === regex` (the property is `@NSCopying`, and C3 tells
  whether a copy is the same object).
- R4. `regularExpressionCheckingResult` with two ranges `{1, 2}` and `{NSNotFound, 0}`:
  `numberOfRanges`, `range`, `range(at: 1)`, `resultType` raw value; and with `count` 0, in its
  own probe (process ends or a result with what range).
- R5. `adjustingRanges(offset:)` with offset 3 and −1 on a result of ranges `{2, 1}` and
  `{NSNotFound, 0}` (does the absent range stay absent?), and with offset −3 (location below
  zero) in its own probe: the process ends or what range.
- R6. `isEqual` of two results of the same match taken by two calls; `copy()` identity; a keyed
  archive round trip of a result (whether it succeeds and keeps ranges and expression).
  In the XML archive, whether equal range components refer to one object or to several when
  they are `NSNotFound` (two absent captures, `r6_result_archive_xml_two_absent`), when they
  belong to different results of one archive (`r6_result_archive_xml_two_results`) and when
  they are large (`1 << 56` in a factory-made result, `r6_result_archive_xml_large_equal`).
- R7. Whether `type(of: result) == NSTextCheckingResult.self` (or a subclass), printed as a
  Boolean only.

### R8–R9: archive boundaries

- R8. Where does sharing of equal boxed range components end, and how are negative
  Swift components represented in the archive?
- R9. Which archive class and superclass chain does each range count produce for factory
  results and matches?

### R10: coding and named ranges of an abstract result

- R10. On a fresh `NSTextCheckingResult()`, each in its own probe: whether `encode(with:)` on a
  keyed archiver returns, and then what the archive holds (the whole XML form: no keys, the keys
  of a concrete result or others), and whether
  `range(withName: "group")` answers a range (`{NSNotFound, 0}` or another) or raises
  (`r10_bare_result_range_withName`). A call that raises ends the process (R64).

## Answers of the oracle run

Probe IDs below refer to the public goldens in
`conformance/goldens/Foundation/NSRegularExpression/`.

- K1–K4. Both classes allow the no-argument initializer. The resulting expression's
  pattern is empty and its capture count is zero (`k1_no_argument_regex`,
  `k1_no_argument_result`). Compilation requires `try` for the pattern initializer
  and accepts omitted options (`k2_default_arguments` and `compile_init_pattern_options`).
  The oracle compiler diagnosed the result's Sendable conformance as explicitly
  unavailable. `k3_result_sendable` records the range of a result captured using
  `nonisolated(unsafe)`. Both `k4_override_matches` and `k4_override_first_match`
  record one call to the enumeration override.
- K5. Both replacement methods call the override in match order with the
  original match ranges and the supplied template. The nonmutating method
  passes the original string with offset zero. The in-place method passes the
  string after earlier replacements and the cumulative UTF-16 offset. In
  `k4_override_replacement_string`, the second in-place call sees
  `x<1>yaaaaz` with offset 1, and both methods produce `x<1>y<2>z`.
- E1–E4. Every `e1_` golden records Cocoa error 2048, only the original pattern under
  `NSInvalidValue`, and a localized description of the form
  `The value “pattern” is invalid.` `e2_empty_pattern` records
  that the pattern initializer rejects an empty string. `e3_option_bit7` and
  `e3_option_bit31` preserve the unknown bits and match twice. `e4_literal_paren`
  matches the literal parenthesis at location 1.
- C1–C5. The original pattern is preserved even with literal matching
  (`c1_pattern_ignore_metacharacters`). `c2_capture_count` and
  `c2_capture_count_literal` record two groups and zero groups, respectively.
  Expressions compare by pattern and options and copy by identity
  (`c3_equal_same`, `c3_equal_options`, `c3_equal_pattern`, `c3_copy_identity`).
  The secure keyed archive keeps the pattern and flags under `NSPattern` and
  `NSOptions` (`c4_archive_roundtrip`, `c4_archive_keys`). Both
  `NSRegularExpression` and `NSTextCheckingResult` report support for secure coding
  (`c4_supports_secure_coding`).
  The expression description ends with its pattern and hex options. The simple
  result description adds its range and expression (`c5_description`,
  `c5_debug_description`, `c5_result_description`).
- O1–O7. `o1_sharp_s`, `o1_kelvin` and `o1_titlecase_digraph` match under case
  folding, and `o1_dotted_i` finds neither Turkish variant. Whitespace and comments
  are ignored, an escaped space remains literal, and a set containing only an
  unescaped space fails compilation (`o2_comments`, `o2_escaped_space`,
  `o2_space_in_set`). Dot-all covers each examined line terminator, with CRLF taken
  together (`o3_dot_crlf`, `o3_dot_crlf_two_dots`, and the other `o3_` goldens).
  Multiline recognizes the examined line endings and Unix mode recognizes LF
  (`o4_anchor_lines_on`, `o4_anchor_lines_unix`, `o5_unix_dollar_cr`,
  `o5_unix_dollar_line_separator`, `o5_unix_dot_cr`). The four `o6_` goldens
  record the UAX #29 boundary differences, including no internal boundaries in
  “can't” and “3.14”. The `o7_` goldens record that inline flags affect matching
  with their scope and leave the initializer options intact.
- O8. With `ignoreMetacharacters` and `allowCommentsAndWhitespace`, the
  simulator ignores the space in `a b` and treats the hash in `a#b` as a
  comment opener (`o8_literal_comments_space`, `o8_literal_comments_hash`).
  This differs from the documented description of the whole pattern as a
  literal string and agrees with [CL]'s use of pattern escaping followed by
  normal compilation with the other options. With `caseInsensitive`, the
  simulator folds case and matches the dot literally
  (`o8_literal_case_insensitive`).
- M1–M9. Empty matches advance to the next position (`m1_zero_length_star`,
  `m1_zero_length_word_boundary`, `m1_zero_length_lookahead`). Dot does not split
  surrogate pairs, and all indices and lengths use UTF-16 (`m2_dot_utf16`,
  `m2_grapheme_cluster`, `m2_offset_after_surrogates`). The `m3_` goldens
  restrict matches to the supplied range, including an empty match at the end.
  Anchored and previous-match-end searches find the contiguous prefix
  (`m4_anchored_contiguous`, `m4_anchored_first_in_range`, `m6_previous_match_end`).
  Anchored `^a` on `"aa"` matches only `{0, 1}` (`m4_anchored_line_start`).
  The `m5_` goldens record transparent word and lookahead boundaries and optional
  range anchoring. The observed lookbehind sees preceding text even with default
  bounds (`m5_transparent_lookbehind`). The `m7_` goldens record numbered groups
  and the absent sentinel. No match also uses that sentinel, unlike a zero-length
  first match (`m8_first_range_no_match`, `m8_first_range_empty_match`). The
  `m9_` goldens record the documented backreference and quantifier behavior.
- F1–F5. Progress calls with nil results precede each match in the progress
  examples. Match flags can carry end flags, and completion adds `completed`
  (`f1_block_both`, `f2_end_flags_dollar`, `f2_end_flags_short`,
  `f2_end_flags_plus_whole`, `f2_end_flags_plus_in_range`).
  Stopping suppresses completion, convenience calls ignore reporting, and retained
  results preserve their captures (`f3_stop_with_completion`,
  `f4_convenience_ignores_reporting`, `f5_result_kept`).
- N1–N4. Named captures correspond to the numbered captures. Absent and unknown
  names use the sentinel (`n1_named_ranges`, `n1_unknown_name`,
  `n2_unmatched_name`). Among the tested names with a leading digit, internal digit,
  underscore or accented letter, only the internal digit was accepted (the `n3_`
  goldens). Brace forms remain literal in templates (`n4_template_name`).
- T1–T5. Absent and out-of-range groups expand to empty text, and a trailing
  backslash disappears (the `t1_` goldens). The digit limit is the decimal width
  of the capture count, including leading zeros within that limit (`t2_twelve_groups`).
  The `t3_` goldens preserve outside text and return the replacement count.
  Empty matches insert text (`t4_zero_length_replace`), and the expansion offset
  moves the source range while leaving the result intact (`t5_replacement_string_offset1`).
- T6–T8. String replacement preserves text outside the requested range
  (`t6_replacing_in_range`) and returns the original text when no match is found
  (`t7_replacing_no_match`). With `.anchored`, both replacement methods replace
  only the contiguous prefix of matches in the tested string. The mutable method
  also reports two replacements (`t8_replacing_anchored`).
- S1–S4. Pattern escaping inserts a backslash before only the characters in
  `*?+[(){}^$|\./` in the recorded domain. Template escaping differs from the
  documented example and the corelibs behavior summarized above. It escapes only
  dollar and backslash (`s1_escaped_pattern_printable`, `s2_escaped_template_printable`).
  The `s1_` and `s2_` “others” probes record the additional characters unchanged.
  Round trips and empty strings are covered by the `s3_` and `s4_` goldens.
- R1–R7. Checking types use bits 0–12 in declaration order, with correction at
  bit 9 and regular expression at bit 10. System and custom types are the low and
  high 32 bits, respectively (`r1_checking_type_raw_values`). Options, matching
  options and flags use successive bits starting at zero in declaration order
  (the three `r2_` goldens). Results retain the expression by identity, the
  factory copies the given ranges, and adjustment produces a new result even for
  zero offset (`r3_result_expression`, `r4_factory_two_ranges`, `r5_adjust_zero`).
  Results archive their ranges and expression, compare by identity in the observed
  case, copy by identity and are instances of a subclass (`r6_result_archive`,
  `r6_result_equality`, `r6_result_copy`, `r7_result_class`).

## Ended the process

Each call below raised an Objective-C exception on the oracle, which ended the process, so the
probe has no golden and was discarded (R64). Nashi must end the process there too.

- M3, `numberOfMatches(in:options:range:)` and `rangeOfFirstMatch(in:options:range:)` of the
  pattern `a` on `"aaaa"`, with range `{0, 5}` and with range `{NSNotFound, 0}`:
  `NSRangeException`, "Range or index out of bounds", for all four. The throw stacks show both
  methods raising inside `enumerateMatches(in:options:range:using:)`; that method, `matches` and
  `firstMatch` were not called with such a range directly. Precondition: the search range lies
  within the string (location not `NSNotFound`, location plus length at most the UTF-16 length).
  One step short and nearest: `m3_range_whole`, `m3_range_last_unit`, `m3_range_empty_at_end`,
  `m3_range_inner`.
- M7, `range(at:)` on the result of `(a)` matching `"a"`, with index -1 and with index
  `numberOfRanges` (2): `NSInvalidArgumentException`, "index ... out of range". Precondition:
  `0 <= index < numberOfRanges`. One step short: `m7_range_at_index_last`.
- R4, `regularExpressionCheckingResult(ranges:count:regularExpression:)` with `count` 0 and the
  expression `(a)`: `NSInvalidArgumentException`, "must have at least one range".
  Precondition: `count >= 1`. One step short: `r4_factory_one_range`.
- R5, `adjustingRanges(offset:)` with offset -3 on a made result whose only range is `{2, 1}`:
  `NSInvalidArgumentException`, "-3 invalid offset for range {2, 1}". Precondition: the offset
  moves no present range's location below 0. That an absent range (`NSNotFound`) is exempt is
  observed by `r5_adjust_to_zero` and `r5_adjust_minus`. One step short: `r5_adjust_to_zero`.

- K1, `resultType` and `range` on the result `NSTextCheckingResult()` makes:
  `NSInvalidArgumentException`, the message saying the selector "cannot be sent to an abstract
  object of class NSTextCheckingResult". Precondition: the receiver is a concrete result, one
  that matching or a factory made. `numberOfRanges` of the bare object answers 1
  (`k1_no_argument_result_count`). One step short: `k1_no_argument_result` (construction alone),
  `k1_no_argument_result_count`. Nearest other inputs: `r1_result_type_of_match` (`resultType`
  of a matched result), `r4_factory_two_ranges` (`range` of a factory-made one).

- R10, `encode(with:)` on the result `NSTextCheckingResult()` makes, with a secure-coding
  keyed archiver: `NSInvalidArgumentException`, the message saying `-encodeWithCoder:` "cannot
  be sent to an abstract object of class NSTextCheckingResult". Precondition: the receiver is a
  concrete result. One step short: `k1_no_argument_result` (construction alone). Nearest other
  inputs: the same call on a matched result (`r10_match_result_encode`).

## Answers from the follow-up oracle run

- E5–E6. For the malformed patterns in `e5_error_description_open_paren` and
  `e5_error_description_lone_star`, the localized failure reason gives the pattern
  in curly double quotes. The error description includes that text and the original
  user info. The integer and fractional values in `e6_invalid_value_integer` and
  `e6_invalid_value_double` appear without quotes or digit grouping in the
  localized description, localized failure reason and error description.
  The boxed Boolean reads as `1` in the localized text and `true` in user info
  (`e6_invalid_value_boolean`). The boxed maximum unsigned integer keeps all its
  unsigned digits in both places (`e6_invalid_value_large_unsigned`). NaN and the
  two infinities read as `NaN`, `INF` and `-INF` in the localized text and as
  `nan`, `+infinity` and `-infinity` in user info (`e6_invalid_value_nan`,
  `e6_invalid_value_infinity`, `e6_invalid_value_negative_infinity`). Native values
  give the same Boolean and nonfinite spellings (`e6_native_value_boolean`,
  `e6_native_value_nan`, `e6_native_value_infinity`, `e6_native_value_negative_infinity`).
  The native minimum integer keeps all its signed digits (`e6_native_value_integer_min`).
  The native Float reads as `0.1` in the localized text and as `0.10000000149011612`
  in user info (`e6_native_value_float`).
- E6, floating-point spellings. Native and boxed integral values of `2` print as
  `2` in both places. Negative zero prints as `-0` in the localized text and as
  `0.0` in user info (`e6_value_double_integral`). The sampled doubles `1e15`
  and `1e16` print as integers, while `1e20` prints as `1E+20` in the localized
  text and `1e+20` in user info (`e6_value_double_large`). For `0.1`, `1e-4`,
  `1e-5` and `1e-7`, the localized text uses `0.1`, `0.0001`, `1E-05` and
  `1E-07`. The corresponding user-info values are `0.10000000000000001`,
  `0.0001`, `1.0000000000000001e-05` and `9.9999999999999995e-08`
  (`e6_value_double_small`).
  Native and boxed doubles from `1e17` through `1e19` use scientific notation
  with uppercase `E` in localized text and lowercase `e` in user info
  (`e6_value_double_decades`). The doubles at and immediately around the signed
  64-bit limits also use scientific notation. The double at the positive boundary
  appears as `9.223372036854776E+18` in localized text and
  `9.2233720368547758e+18` in user info (`e6_value_double_int64_max`,
  `e6_value_double_int64_min`). Positive Float and Double zeros appear as
  `0` in localized text and `0.0` in user info (`e6_value_positive_zero`).
  The next Double above `1e16` prints as `1E+16` in localized text and
  `10000000000000002` in user info. At `2^54`, the respective spellings are
  `1.801439850948198E+16` and `18014398509481984`. The same split between
  scientific notation and exact integer digits holds for the sampled `5e16`,
  the Double immediately below `1e17`, and the two sampled negative values,
  for both native and boxed numbers (`e6_value_double_seventeen_digits`).
- E6, fractional precision and large Floats. The Doubles immediately above and
  below 1 both appear as `1` in the localized text, and the sum of 0.1 and 0.2
  appears as `0.3`. The square root of 2 and one third retain 16 significant
  digits (`e6_value_double_fraction_digits`). For Floats, one third and the
  square root of 2 appear as `0.3333333` and `1.414214`, and the Float immediately
  above 1 appears as `1`. The sampled Float just below 1 in magnitude
  on the negative side appears as `-0.9999999`
  (`e6_value_float_fraction_digits`). The large Float samples
  use seven significant digits in scientific notation, except that 10^7 appears
  as `10000000` (`e6_value_float_large`). In all three probes, boxed and native
  values agree, and the user-info text retains the more precise floating-point
  value.
- E6, Float notation cutoff. The localized text prints the Float immediately
  below `1e7` as `9999999` and the one immediately above it as `1E+07`.
  The negative cases print `-10000000` at `-1e7` and `-1E+07` at the next
  greater magnitude (`e6_value_float_cutoff`). The sampled integral Floats
  from 10000010 through 16777215 use scientific notation with up to seven
  significant digits (`e6_value_float_above_cutoff`). Native and boxed values
  agree, and user info retains the exact integer spellings in both probes.
- E6, Doubles near whole numbers. The localized text rounds both immediate
  neighbors of ±2 and ±10 to the whole number (`e6_value_double_whole_neighbors`).
  It also rounds the sampled neighbor above `1e6` and both neighbors of `1e15`
  to the whole number. The sampled integral neighbor below `1e16` in magnitude
  keeps its full integer spelling for either sign, and the negative neighbor
  above `1e16` in magnitude prints as `-1E+16`
  (`e6_value_double_whole_neighbors_large`). At the sampled distances of 2,
  4, 8, 16 and 64 representable steps above 3, the localized text retains
  fractional digits (`e6_value_double_whole_distance`). Native and boxed
  values agree, and user info retains the more precise spelling. At 2 and 4
  representable steps on either side of `1e15`, the localized text prints
  `1000000000000000`. At 8 steps, it prints the exact integer on each side
  (`e6_value_double_whole_distance_1e15`). At 1, 2, 4 and 8 steps on either
  side of `5e15`, it prints the exact integers for both native and boxed
  values (`e6_value_double_whole_distance_5e15`).
- E7. Each tested key, code and domain renders the native and boxed values as
  `true`, `+infinity` and `0.10000000149011612` in the user-info portion of
  `description` (the `e7_other_key_`, `e7_other_code_` and `e7_custom_domain_`
  goldens). Cocoa code 2048 with the other key gives “The value is invalid.”
  as both localized description and failure reason. Cocoa code 2049 and the
  custom domain give the generic localized description with their domain
  and code, a nil failure reason, and `"(null)"` in `description`.
  Under the other key, the signed-limit doubles keep the same scientific notation
  in user info as under `NSInvalidValue` (`e7_other_key_int64_max`,
  `e7_other_key_int64_min`). Native and boxed floating zeros under the other key
  print as `0.0`, including the sampled negative Double zero (`e7_other_key_zero`).
- C4, R6. The expression XML archive stores `NSOptions` as a scalar integer and
  `NSPattern` as a reference to a string (`c4_archive_xml`). The result archives
  store `NSRegularExpression` as an object reference, the whole-match location and length
  as scalar integers, and `NSRangeArray` as a mutable array of boxed ranges in match and
  capture order. Each `NSValue` box has scalar `NS.special` equal to 4 and object
  references under `NS.rangeval.length` and `NS.rangeval.location`. References for
  equal small integers are reused within and across results in one archive. References for `NSNotFound`
  and `1 << 56` are distinct for each occurrence (`r6_result_archive_xml_two_absent`,
  `r6_result_archive_xml_two_results`, `r6_result_archive_xml_large_equal`). An absent capture is boxed
  with location `NSNotFound` and length zero
  (`r6_result_archive_xml_absent`, `r6_result_archive_xml_present`). The archives name
  `NSSimpleRegularExpressionCheckingResult` for results of one to three ranges.
  The four-range result names `NSExtendedRegularExpressionCheckingResult`
  (`r6_result_archive_xml_present`, `r6_result_archive_xml_two_results`,
  `r6_result_archive_xml_absent`, `r6_result_archive_xml_two_absent`).
- R8. `r8_archive_component_sharing` records one shared object for equal components at
  the sampled nonnegative values below 2^55, including 2^55 − 1. It records four
  distinct objects at 2^55, 2^55 + 1, and the larger sampled values.
  `r8_archive_negative_components` records a signed scalar whole-match location of
  −1 and unsigned 64-bit representations of the negative boxed locations. Each repeated
  negative location has a separate object reference, while zero lengths share a reference.
- R9. `r9_archive_class_by_count` records the simple class for one through three ranges,
  the extended class for four through seven, and the complex class at every sampled
  count from eight through 1000. All three classes archive with the same superclass
  chain, `NSRegularExpressionCheckingResult`, `NSTextCheckingResult`, `NSObject`.
  `r9_archive_class_of_matches` confirms the same transitions for matched results.
- K1. A bare expression has zero option bits and finds zero matches on `"abc"`.
  The first-match probe records the absent range (`k1_no_argument_regex_options`,
  `k1_no_argument_regex_count`, `k1_no_argument_regex_first`). A bare result reports one
  range (`k1_no_argument_result_count`). The type and range accessors are covered under
  "Ended the process".
- M4, F1. With anchoring and both reporting options, `a` on `"ba"` sends only
  completion. The two `a*` probes send a zero-length match at the first gap, then
  completion with `hitEnd`. On `"aaba"` a length-two match precedes the zero-length
  match. None of these three runs records a progress call
  (`m4_anchored_reporting_gap`, `m4_anchored_reporting_empty_gap`,
  `m4_anchored_reporting_empty_after`). Anchored `(?=b)` on `"ba"` sends
  `{0, 0}` with no flags, then completion with only `completed`
  (`m4_anchored_reporting_lookahead`). Anchored `a` on `"abb"` sends
  `{0, 1}` with no flags, then completion with only `completed`
  (`m4_anchored_reporting_after_match`). Anchored `ab` on `"aba"` sends
  `{0, 2}` with no flags, then completion with `hitEnd`
  (`m4_anchored_reporting_partial`).
- M4. With `anchorsMatchLines` and `.anchored`, `^b` finds no matches when
  the search range starts on any of the tested line terminators, including LF
  and CRLF, in either line separator mode (`m4_anchored_lines_leading_terminator`).
  For the tested LF and CRLF strings, a range beginning on the `b` matches it
  and a range beginning within the separator finds no match
  (`m4_anchored_lines_range_start`). On `"a\na"`, `^a` matches only the first
  `a`. On `"a\na\n"`, `^a\n` matches both lines because the second match
  starts where the first ends (`m4_anchored_lines_later_line`).
  The tested patterns starting with a character class or literal also reject
  matches at later offsets (`m4_anchored_lines_class`,
  `m4_anchored_lines_literal`). The tested assertions reject later offsets as
  well. A multiline dollar assertion still matches at offset zero on a string
  beginning with LF (`m4_anchored_lines_assertion`).
- R10. On the result `NSTextCheckingResult()` makes, `range(withName: "group")` returns
  `{NSNotFound, 0}` (`r10_bare_result_range_withName`). Its `encode(with:)` raises; see
  "Ended the process". The direct keyed encode of a matched result writes
  `NSRegularExpression`, `NSRangeLocation`, `NSRangeLength` and `NSRangeArray`
  at archive top level (`r10_match_result_encode`).

## Not probed

- The localized precision for other large fractional values under Cocoa code
  2048. Nashi rounds a Double to the nearest whole number, with ties going to
  even, when the difference fits within half a unit at the whole number's
  sixteen-digit decimal precision. Floats use seven significant digits.
  Oracle results are pending for the native and boxed samples at and adjacent to
  `999999999999999.25`, `1000000000000001.5` and `1000000.25 as Float`.
  The localized text below the decade boundary distinguishes preserved
  fractions from decimal rounding or whole-number conversion
  (`e6_value_double_below_1e15_precision`). Above the boundary, the two
  half-integers have opposite parity in their lower whole numbers, which
  distinguishes ties-to-even from consistently rounding in one direction
  (`e6_value_double_above_1e15_tie`). The Float samples include adjacent
  fractions and half-integers of both parities to distinguish seven-digit
  rounding from text that preserves the fractional digits
  (`e6_value_float_million_precision`).

- Floating-point formatting outside Cocoa code 2048 beyond the E7 samples: the integer
  limits and zeros at other codes and domains. Probing those values at code 2049 and in a
  custom domain would settle it.
- Matching input longer than `Int32.max` UTF-16 code units. A bounded oracle run with
  `Int32.max + 1` copies of `a`, pattern `a`, and a range covering the first code unit
  would show whether enumeration delivers a match and completion with `.reportCompletion`.
  Nashi traps at this length because its ICU text input takes a 32-bit length.
- Thread safety and long matches: `reportProgress` frequency and `internalError` need inputs
  whose cost cannot be bounded on the oracle; they stay unspecified. What would settle the flag:
  a pattern ICU stops with a stack or time limit (for example `(a|a)*b` on a few thousand `a`)
  run under a bounded harness, recording whether a completion call carries `internalError`.
- Unicode data: which characters `\w`, `\d`, `\p{...}` accept depends on the Unicode version of
  iOS's ICU and of the pinned ICU of the target; probes use characters of long standing only.
  A probe of a recently encoded character would settle the version.
