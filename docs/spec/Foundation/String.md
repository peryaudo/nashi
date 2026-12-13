<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/String

Spec memo for the members Foundation adds to `String` and `StringProtocol` (PROMPT.md §7.6
step 2). Every statement is an own-words summary of the cited page; nothing is quoted.
"Unspecified" marks what the pages do not say; each such item names the public probes that ask
the oracle. Probe names are relative to `conformance/probes/Foundation/String/`.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time. `SP/` stands for
`https://developer.apple.com/documentation/swift/stringprotocol/`, `S/` for
`https://developer.apple.com/documentation/swift/string/`, and `NS/` for
`https://developer.apple.com/documentation/foundation/nsstring/`. The Swift pages give the
declarations and availability and mostly one sentence; the behavior is described on the page of
the `NSString` method each member forwards to, which is cited beside it.

| Tag | Swift page | `NSString` page |
|---|---|---|
| [cap] | SP/capitalized | NS/capitalized |
| [compSet] | SP/components(separatedby:)-4j26n | NS/components(separatedby:)-27x9g |
| [compStr] | SP/components(separatedby:)-8gl9t | NS/components(separatedby:)-238fy |
| [trim] | SP/trimmingcharacters(in:) | NS/trimmingcharacters(in:) |
| [replOcc] | SP/replacingoccurrences(of:with:options:range:) | NS/replacingoccurrences(of:with:options:range:) |
| [replChars] | SP/replacingcharacters(in:with:) | NS/replacingcharacters(in:with:) |
| [range] | SP/range(of:options:range:locale:) | NS/range(of:options:range:locale:) |
| [rangeChar] | SP/rangeofcharacter(from:options:range:) | NS/rangeofcharacter(from:options:range:) |
| [pad] | SP/padding(tolength:withpad:startingat:) | NS/padding(tolength:withpad:startingat:) |
| [addPct] | SP/addingpercentencoding(withallowedcharacters:) | NS/addingpercentencoding(withallowedcharacters:) |
| [remPct] | SP/removingpercentencoding | NS/removingpercentencoding |
| [data] | SP/data(using:allowlossyconversion:) | NS/data(using:allowlossyconversion:) |
| [ciCmp] | SP/caseinsensitivecompare(_:) | NS/caseinsensitivecompare(_:) |
| [cmp] | SP/compare(_:options:range:locale:) | NS/compare(_:options:range:locale:) |
| [prefix] | SP/commonprefix(with:options:) | NS/commonprefix(with:options:) |
| [fold] | SP/folding(options:locale:) | NS/folding(options:locale:) |
| [len] | SP/lengthofbytes(using:) | NS/lengthofbytes(using:) |
| [maxLen] | SP/maximumlengthofbytes(using:) | NS/maximumlengthofbytes(using:) |
| [canConv] | SP/canbeconverted(to:) | NS/canbeconverted(to:) |
| [append] | SP/appending(_:) | NS/appending(_:) |
| [lines] | SP/enumeratelines(invoking:) | NS/enumeratelines(_:) |
| [lineRange] | SP/linerange(for:) | NS/linerange(for:) |
| [paraRange] | SP/paragraphrange(for:) | NS/paragraphrange(for:) |
| [nfd] | SP/decomposedstringwithcanonicalmapping | NS/decomposedstringwithcanonicalmapping |
| [nfc] | SP/precomposedstringwithcanonicalmapping | |
| [nfkd] | SP/decomposedstringwithcompatibilitymapping | |
| [nfkc] | SP/precomposedstringwithcompatibilitymapping | NS/precomposedstringwithcompatibilitymapping |
| [enumSub] | SP/enumeratesubstrings(in:options:_:) | NS/enumeratesubstrings(in:options:using:) |
| [transform] | SP/applyingtransform(_:reverse:) | NS/applyingtransform(_:reverse:) |
| [initData] | S/init(data:encoding:) | NS/init(data:encoding:) |
| [initBytes] | S/init(bytes:encoding:) | |
| [fmt] | S/init(format:_:) | NS/init(format:_:) |
| [fmtArgs] | S/init(format:arguments:) | |
| [fmtLoc] | S/init(format:locale:_:) | |
| [fmtLocArgs] | S/init(format:locale:arguments:) | |

| Tag | Other pages |
|---|---|
| [SP] | https://developer.apple.com/documentation/swift/stringprotocol |
| [S] | https://developer.apple.com/documentation/swift/string |
| [NSString] | https://developer.apple.com/documentation/foundation/nsstring |
| [CmpOpt] | S/compareoptions, NS/compareoptions and its constants `caseinsensitive`, `literal`, `backwards`, `anchored`, `numeric`, `diacriticinsensitive`, `widthinsensitive`, `forcedordering`, `regularexpression` (each at NS/compareoptions/<name>) |
| [EnumOpt] | S/enumerationoptions, NS/enumerationoptions and its constants `bylines`, `byparagraphs`, `bycomposedcharactersequences`, `bywords`, `bysentences`, `reverse`, `substringnotrequired`, `localized` (each at NS/enumerationoptions/<name>) |
| [Enc] | S/encoding |
| [ST] | https://developer.apple.com/documentation/foundation/stringtransform and its constants `stripdiacritics`, `stripcombiningmarks`, `fullwidthtohalfwidth`, `toxmlhex`, `tounicodename`, `hiraganatokatakana`, `tolatin` (each at .../stringtransform/<name>) |
| [lineStart] | NS/getlinestart(_:end:contentsend:for:) |
| [fmtSpec] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/formatSpecifiers.html |

## Scope

In this area: 29 members of `StringProtocol` and 6 initializers of `String`, all of which exist
only with `import Foundation`, and six types the probes need as inputs. They are the 41 entries
of `api-docs/Foundation.json` with `"area": "Foundation/String"`. The documentation files the
members under the Swift module's `String` and `StringProtocol` pages [SP], [S]; they are listed
in `api-docs/Foundation.json` because the module that declares them is Foundation.

- Members: `capitalized`, the two `components(separatedBy:)`, `trimmingCharacters(in:)`,
  `replacingOccurrences(of:with:options:range:)`, `replacingCharacters(in:with:)`,
  `range(of:options:range:locale:)`, `rangeOfCharacter(from:options:range:)`,
  `padding(toLength:withPad:startingAt:)`, `addingPercentEncoding(withAllowedCharacters:)`,
  `removingPercentEncoding`, `data(using:allowLossyConversion:)`, `caseInsensitiveCompare(_:)`,
  `compare(_:options:range:locale:)`, `commonPrefix(with:options:)`, `folding(options:locale:)`,
  `lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`, `canBeConverted(to:)`,
  `appending(_:)`, `enumerateLines(invoking:)`, `lineRange(for:)`, `paragraphRange(for:)`, the
  four normalization properties, `enumerateSubstrings(in:options:_:)`, and
  `applyingTransform(_:reverse:)`.
- Initializers: `init(data:encoding:)`, `init(bytes:encoding:)`, `init(format:_:)`,
  `init(format:arguments:)`, `init(format:locale:_:)`, `init(format:locale:arguments:)`.
- Types, by type only (`membersTranscribed: false` for the structs): the typealiases
  `String.CompareOptions` and `String.EnumerationOptions`, and the structs `String.Encoding`,
  `NSString.CompareOptions`, `NSString.EnumerationOptions`, `StringTransform`. The probes use
  their documented constants as inputs; their own members belong to their own areas.
- Added for the target (2026-12-08, 43 entries, no compile probe of their own; the behavior
  probes of the members above use each of them): the members of `NSString.EnumerationOptions`
  and `StringTransform` and the members of `CharacterSet` that the probes pass and the target's
  Foundation lacks ("Declarations" lists them). With them the area has 84 entries.
- Added later (2026-12-08 to 2026-12-12): the other eight `StringTransform` constants
  ("Declarations"), and `String.init(utf16CodeUnits:count:)`, which `Foundation/NSString`
  declares and specifies (A36 of that memo, page
  https://developer.apple.com/documentation/swift/string/init(utf16codeunits:count:)) and whose
  compile probe is that area's `compile_String_init_utf16CodeUnits_count`; api-docs files it
  under this area because it is an initializer of `String`. With them the area has 94 entries.

Not in this area, and absent from `api-docs` until their own areas add them:

- The three `contains(_:)` of [SP]. Which module's overload a call picks cannot be told from a
  probe, and two of the three have no description.
- The localized members (`localizedCapitalized`, `localizedCompare(_:)`,
  `localizedStandardContains(_:)`, `capitalized(with:)`, `lowercased(with:)`,
  `localizedStringWithFormat(_:_:)`, and the like): they read the current locale, which a probe
  may not depend on (PROMPT.md §7.1).
- The file and URL members (`write(to:atomically:encoding:)`, `init(contentsOf:)`, ...), the
  path members of `NSString`, the C-string members (`cString(using:)`, `getCString`,
  `getBytes`, `init(cString:encoding:)`), `substring(from:)` and its siblings, the property-list
  members, linguistic tagging, and `completePath`.
- `CharacterSet`, `Data`, `Locale`, `ComparisonResult`, and `NSNumber` are inputs and outputs
  here and areas of their own; a difference in them shows up in these probes too.

## Documented behavior

All members are available from iOS 8.0 except `applyingTransform(_:reverse:)` (iOS 9.0);
`NSString.CompareOptions`, `NSString.EnumerationOptions`, and `StringTransform` are listed from
iOS 2.0. Nothing in the area is deprecated. The members of `StringProtocol` apply to `String`
and `Substring` alike; ranges are `Range<String.Index>` (or a range expression over
`String.Index`) where `NSString` uses `NSRange`.

Options [CmpOpt]
- `caseInsensitive` ignores case; `literal` asks for exact, character-by-character equivalence;
  `backwards` searches from the end; `anchored` confines a search to the start of the string,
  or to its end together with `backwards`.
- `numeric` compares runs of digits by value, so that 2 sorts before 7 and 7 before 25. It
  covers digits only (no sign, separator, or decimal point) and applies to comparing, not to
  searching.
- `diacriticInsensitive` treats a letter with a diacritic as its base letter;
  `widthInsensitive` treats full-width and half-width forms as the same.
- `forcedOrdering` makes a comparison of strings that are equivalent but not identical come out
  ascending or descending instead of equal; the page's example puts the lowercase string after
  the uppercase one under `caseInsensitive`.
- `regularExpression` reads the search string as an ICU regular expression; only
  `caseInsensitive` and `anchored` combine with it, and it works only in the `range(of:...)`
  family and `replacingOccurrences`.

`capitalized` [cap]
- The first character of every word becomes uppercase and the others lowercase. A word is a
  run of characters between spaces, tabs, and line terminators (those of [lineStart]);
  punctuation that usually separates words is not taken into account.
- The mapping is the canonical one and does not depend on the locale. The result may differ in
  length from the receiver.

`components(separatedBy:)` with a string [compStr]
- The pieces come in their order in the receiver. Two separators in a row give an empty piece
  between them; a separator at the start or the end gives an empty first or last piece. A
  receiver without the separator gives one piece, the receiver itself.

`components(separatedBy:)` with a character set [compSet]
- The same rules, with every character of the set a separator on its own.

`trimmingCharacters(in:)` [trim]
- Removes characters of the set from both ends. A receiver made only of such characters gives
  the empty string.

`replacingOccurrences(of:with:options:range:)` [replOcc]
- Every occurrence of the target inside the search range, found with the given options, is
  replaced. `options` defaults to none and the range to the whole string.

`replacingCharacters(in:with:)` [replChars]
- The characters of the range are replaced by the replacement.

`range(of:options:range:locale:)` [range]
- The first occurrence of the search string inside the search range, or `nil`. An empty search
  string is never found.
- Options that apply: `caseInsensitive`, `literal`, `backwards`, `anchored`.
- Matching is by canonical equivalence, so the matched range can have another length than the
  search string.
- A `nil` locale means the system locale. The locale changes what counts as equal: in Turkish a
  case-insensitive search pairs capital I with dotless small i.
- The returned range is in the coordinates of the whole string, not of the search range.

`rangeOfCharacter(from:options:range:)` [rangeChar]
- The range of the first character of the receiver, inside the search range, that is in the
  set; `nil` when there is none. Options that apply: `anchored`, `backwards`.
- No normalization takes place: a set holding a precomposed letter does not match the same
  letter written as base plus combining mark.

`padding(toLength:withPad:startingAt:)` [pad]
- A shorter length cuts characters off the end. A longer one appends the pad string as often as
  needed, beginning inside the pad string at the given index and wrapping around.

`addingPercentEncoding(withAllowedCharacters:)` [addPct]
- Every character outside the allowed set is replaced by the percent escapes of its UTF-8
  bytes. Members of the allowed set outside 7-bit ASCII are ignored, so such characters are
  always escaped. A percent sign that is not allowed is escaped again. `nil` when the
  conversion is impossible.

`removingPercentEncoding` [remPct]
- Each percent escape sequence becomes the character its bytes spell in UTF-8. `nil` when the
  receiver holds an invalid escape sequence.

`data(using:allowLossyConversion:)` [data]
- The receiver in the given encoding, as an external representation: with a byte order mark
  where the encoding needs one to state its byte order.
- Without lossy conversion (the default) the result is `nil` when some character has no exact
  representation. With it, characters may be dropped or changed; the page's example is an
  accented capital turning into the plain letter in ASCII.

`caseInsensitiveCompare(_:)` [ciCmp]
- The same as comparing with `caseInsensitive` as the only option. The result says whether the
  receiver sorts before, with, or after the argument.

`compare(_:options:range:locale:)` [cmp]
- Compares the part of the receiver in the range (default: all of it) with the argument.
  Options that apply: `caseInsensitive`, `literal`, `numeric`.
- A `nil` locale is the system locale; the locale changes both equality and order (where an
  accented letter sorts, for one).

`commonPrefix(with:options:)` [prefix]
- The longest run from the start in which the two strings are equivalent, under
  `caseInsensitive` and `literal` when given. The result is made of the receiver's characters,
  also where the argument spells the same text with other code points.

`folding(options:locale:)` [fold]
- Removes the distinctions named by `caseInsensitive`, `widthInsensitive`, and
  `diacriticInsensitive`, for comparing afterwards. `nil` is the system locale. The locale
  matters: capital I folds to small i in English and to dotless small i in Turkish.

`lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`, `canBeConverted(to:)` [len], [maxLen], [canConv]
- `lengthOfBytes` is the exact number of bytes of the receiver in the encoding, as an internal
  representation (no byte order mark) and without a terminator; 0 when the receiver cannot be
  converted.
- `maximumLengthOfBytes` is an upper estimate computed in constant time, which may be far
  above the exact number.
- `canBeConverted` is true when nothing would have to be changed or dropped; it agrees with
  `data(using:)` being non-`nil`.

`appending(_:)` [append]
- A new string: the receiver followed by the argument.

`enumerateLines(invoking:)` [lines], [lineStart]
- Calls the closure with each line without its terminator; setting the `inout` flag stops the
  enumeration.
- Line terminators: LF, CR, CR LF, U+0085, U+2028, U+2029, the longest match taken first.

`lineRange(for:)`, `paragraphRange(for:)` [lineRange], [paraRange], [lineStart]
- The range of the whole lines (paragraphs) that the given range touches, terminators included.
- Paragraphs end only at CR, LF, and U+2029.

Normalization [nfd], [nfc], [nfkd], [nfkc]
- The receiver in Unicode normalization form D, C, KD, and KC.

`enumerateSubstrings(in:options:_:)` [enumSub], [EnumOpt]
- Calls the closure for each piece of the kind chosen (`byLines`, `byParagraphs`,
  `byComposedCharacterSequences`, `byWords`, `bySentences`) inside the range, with the piece,
  its range, and its enclosing range, and an `inout` stop flag.
- The enclosing range adds the separators that follow the piece; the first one also takes in
  what precedes the first piece. Enclosing ranges do not overlap and together cover the
  enumerated range.
- `reverse` enumerates from the end. `substringNotRequired` passes `nil` instead of the piece.
  `localized` uses the current locale and is not probed.
- The Swift page says that without options the closure is called once with the given range;
  [EnumOpt] says the by-lines kind is the one equivalent to `lineRange(for:)` and gives no
  value for an empty option set. See "Unspecified".

`applyingTransform(_:reverse:)` [transform], [ST]
- Applies an ICU transform; `nil` when it cannot be applied. `StringTransform` constants are a
  subset of ICU's transforms, and a value can be made from any identifier string.
- `fullwidthToHalfwidth`, `toXMLHex`, and `hiraganaToKatakana` are reversible; `toUnicodeName`
  writes each character as its Unicode name in braces after a backslash and N.

`init(data:encoding:)`, `init(bytes:encoding:)` [initData], [initBytes]
- The text the bytes spell in the encoding; `nil` when they are not valid for it.
- `init(bytes:encoding:)` takes any sequence of bytes and does not stop at a zero byte.

Format initializers [fmt], [fmtArgs], [fmtLoc], [fmtLocArgs], [fmtSpec]
- The format string is a template whose specifiers are filled from the arguments, given as a
  variadic list or as an array, with or without a locale.
- Specifiers follow the IEEE printf specification, with `%@` for an object (its description,
  localized when the object can do that) and `n$` positional arguments. `%d`, `%u`, `%x`, `%X`,
  `%o` take 32-bit integers unless a length modifier (`h`, `hh`, `l`, `ll`, `q`, `z`, `t`, `j`)
  says otherwise; `%f`, `%e`, `%E`, `%g`, `%G`, `%a`, `%A`, `%F` take a `double`; `%c` is an
  8-bit character, `%C` a UTF-16 code unit, `%s` a zero-terminated C string read in the system
  encoding, `%%` a percent sign.
- The page of `init(format:arguments:)` says its values are substituted by the user's default
  locale, while the page of `init(format:_:)` names no locale. See "Not probed".

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it.

`capitalized`
- Which punctuation starts a new word after all (apostrophe, hyphen, period, underscore, slash,
  brackets): `capitalized_punctuation`.
- Letters after digits, and Unicode spaces other than space and tab: `capitalized_digits`,
  `capitalized_unicode_spaces`.
- Title case against upper case for digraphs, and the expansion of sharp s:
  `capitalized_non_ascii`.
- A `Substring` that begins inside a word: `capitalized_substring`.

`components(separatedBy:)`
- An empty receiver, an empty separator string, an empty set: `components_string_empty_receiver`,
  `components_string_empty_separator`, `components_set_empty_string`, `components_set_empty_set`.
- Overlapping occurrences of the separator: `components_string_overlapping`,
  `components_string_odd_overlap`.
- Whether the string separator matches by canonical equivalence, and whether it matches the
  base letter of a combining sequence: `components_string_canonical`,
  `components_string_partial_grapheme`.
- Whether the set form splits a base letter from its combining mark, and how it treats a scalar
  outside the BMP and CR LF: `components_set_combining`, `components_set_non_bmp`,
  `components_set_non_bmp_only`, `components_set_crlf`.

`trimmingCharacters(in:)`
- Which characters `whitespacesAndNewlines` trims (no-break, ideographic, and zero-width
  spaces, U+FEFF, U+180E): `trimming_unicode_spaces`.
- Whether a base letter in the set is trimmed away from its combining mark, and whether a
  precomposed letter matches its base: `trimming_combining`.
- Scalars outside the BMP: `trimming_non_bmp`.

`replacingOccurrences(of:with:options:range:)`
- An empty target: `replacing_empty_target`.
- Overlapping occurrences, and from which end they are paired under `backwards`:
  `replacing_overlapping`, `replacing_backwards`, `replacing_backwards_odd`.
- Whether inserted text is searched again: `replacing_no_rescan`.
- With default options either half of CR LF can match independently. For `a\r\nb`,
  `replacing_crlf_cr` gives `a|\nb` and `replacing_crlf_lf` gives `a\r|b`. When the target
  is the whole pair, `replacing_crlf_crlf_in_crcrlf` turns `\r\r\nb` into `\r|b`, leaving
  the first CR intact.
- What `anchored` means for "every occurrence": `replacing_anchored`,
  `replacing_anchored_backwards`.
- A match must fit entirely inside the range. Searching the first five units of
  `abcabc` for `abc` replaces only the first occurrence, giving `#abc`. An empty range
  leaves the receiver unchanged (`replacing_range_boundary`).
- With `regularExpression`: template references in the replacement, an expression that matches
  the empty string, and a pattern that does not compile: `replacing_regex_template`,
  `replacing_regex_empty_match`, `replacing_regex_invalid_pattern`. The first records
  `value<-key` for `$2<-$1` and `a[b]c` for `[$0]` around the middle letter.
  The second gives `-a-b-c-` for `x*` on `abc`, and the third leaves `a(b` unchanged
  for the invalid pattern `(`. `replacing_regex` replaces each digit run, and
  `replacing_regex_case_insensitive` replaces all three case variants.
  `replacing_regex_anchored` replaces the initial run only and preserves `-aaa` intact.
- `replacing_regex_lookbehind` replaces only the first `b` in `ab cb` for `(?<=a)b`,
  yielding `aX cb`. The supplied range anchors `^a` on the last two letters of `baa`
  and `a$` on the first two of `aab` in `replacing_regex_range_caret` (`bXa`) and
  `replacing_regex_range_dollar` (`aXb`).
- `replacing_regex_word_boundary` records `\b` at word start and end around ASCII punctuation
  (`ab, cd-ef`), around a non-ASCII letter (`été x`) and around an apostrophe (`it's`); the
  oracle's golden decides where the boundaries fall.
- With `(a)` matching `a`, `replacing_regex_template_two_digit_group` records `a0` for
  `$10` and `replacing_regex_template_absent_group` records `[]` for `[$2]`.
  `replacing_regex_template_backslash_dollar` records literal `$1` for `\$1`, and
  `replacing_regex_template_backslash_letter` records `n\` for `\n\\`.
- Whether `$0` and backslashes in the replacement are literal without `regularExpression`:
  `replacing_template_literal_without_regex`.
- In `replacing_canonical` the decomposed target `e\u{301}` matches the precomposed
  `é` in `café` by default, yielding `cafE`. With `literal` the text stays unchanged.
  In `replacing_partial_grapheme` a search for `e` in `e\u{301}e` replaces only the final
  `e`, giving `e\u{301}o`.

`replacingCharacters(in:with:)`
- Replacement affects only the selected scalars. Replacing the base leaves U+0301 in place
  (`replacingCharacters_inside_grapheme`). Removing the base can leave U+0303 at the start,
  and removing the final U+0323 keeps the base (`replacingCharacters_remove_trailing_mark`).
  In `"pe\u{301}r"`, removing the accent yields `"per"` and replacing it with U+0300 leaves
  separate U+0065 and U+0300 (`replacingCharacters_remove_leading_mark`).
- Range expressions other than `Range`: `replacingCharacters_closed_range`,
  `replacingCharacters_partial_ranges`.
- Indices of the base string used on a `Substring`: `replacingCharacters_substring_receiver`.

`range(of:options:range:locale:)`
- An empty search string in an empty receiver: `range_empty_search`.
- Whether a search string matches part of a grapheme cluster (the base of a combining sequence,
  a combining mark alone, one person of a ZWJ sequence), with and without `literal`:
  `range_partial_grapheme`, `range_zwj_sequence`.
- `regularExpression` with `backwards`, and an expression that matches the empty string:
  `range_regex_backwards`, `range_regex_empty_match`.
- Whether `numeric` changes a search (the page says it does not apply): `range_numeric_option`.
- `diacriticInsensitive` and `widthInsensitive` in a search, which [range] does not list:
  `range_diacritic_insensitive`, `range_width_insensitive`.
- Both nil and `en_US` miss dotless i in `DIYARBAKIR` and plain i in `İZMİR`
  (`range_locale_turkish`, `range_locale_turkish_capital_dot`, E7 and E18).
- With `caseInsensitive`, a search for U+0131 in `I` finds UTF-16 range `0..<1` for `tr`,
  `trv_TW`, `azb_IR` and `az`, and no match for `tk` or `en_US` (`range_locale_turkic_codes`, E18).
- In `abcabc`, searching for `abc` in `1..<5` finds neither cut occurrence. Searching
  for `a` in `3..<3` also gives nil (`range_search_range_excludes`).

`rangeOfCharacter(from:options:range:)`
- The length of the range for a scalar outside the BMP: `rangeOfCharacter_non_bmp`.
- Whether the range of a matched base letter includes its combining mark, and whether a mark
  alone can be found: `rangeOfCharacter_decomposed_base`.
- An empty set and an empty receiver: `rangeOfCharacter_empty_set`,
  `rangeOfCharacter_empty_string`.

`padding(toLength:withPad:startingAt:)`
- The unit of the length (UTF-16 code units or characters): `padding_counts_utf16`.
- A cut inside a combining sequence or a surrogate pair: `padding_truncate_combining`,
  `padding_truncate_surrogate`.
- A start index at the last position of the pad string: `padding_multi_character_pad`.

`addingPercentEncoding(withAllowedCharacters:)`
- The case of the hexadecimal digits: `percent_add_utf8`.
- Whether the receiver is normalized first: `percent_add_no_normalization`.
- What each of the six predefined URL sets allows (query, path, host, fragment, user,
  password): `percent_add_query`, `percent_add_path`, `percent_add_host`,
  `percent_add_fragment_set`, `percent_add_user_set`, `percent_add_password_set`.
- Control characters and U+0000: `percent_add_control_characters`.
- When the result is `nil`: not reachable from a Swift string, see "Not probed".

`removingPercentEncoding`
- Which sequences are invalid: non-hexadecimal digits, a cut-off escape, a lone percent sign,
  bytes that are not UTF-8: `percent_remove_invalid_hex`, `percent_remove_truncated`,
  `percent_remove_invalid_utf8`.
- Lowercase hexadecimal digits, a plus sign, `%00`, text that is already outside ASCII, and
  whether decoding runs once: `percent_remove_lowercase_hex`, `percent_remove_plus`,
  `percent_remove_nul`, `percent_remove_non_ascii_kept`, `percent_remove_single_pass`.

`data(using:allowLossyConversion:)`
- Which byte order `utf16` and `utf32` write and whether both carry a mark; whether the
  explicit-endian encodings carry none: `data_utf16_byte_order_mark`,
  `data_utf16_explicit_endianness`, `data_utf32`.
- The empty string in an encoding with a mark: `data_empty`.
- What lossy conversion writes for an accented letter, a character with no near equivalent, a
  scalar outside the BMP (one substitute or two), and a combining sequence: `data_ascii_lossy`,
  `data_ascii_lossy_non_bmp`, `data_ascii_lossy_decomposed`.
- Lossy ISO Latin 1 substitutes `?` even for an accented letter outside the encoding
  (`data_iso_latin1_lossy`, E6).
- Strict `data(using: .nonLossyASCII)` returns nil for `"a\u{E9}\u{3042}"`
  (`data_non_lossy_ascii`). This differs from convertibility (X2).
- Whether `unicode` is the same encoding as `utf16`: `data_unicode_same_as_utf16`.
- Whether UTF-8 output is normalized: `data_utf8_no_normalization`.

`init(data:encoding:)`, `init(bytes:encoding:)`
- Empty data: `init_data_empty`, `init_bytes_empty`.
- `utf16` without a byte order mark, and with either mark: `init_data_utf16_no_mark`,
  `init_data_utf16_byte_order_mark`, `init_bytes_utf16_byte_order_mark`.
- Whether an explicit-endian encoding keeps a leading mark as a character, and whether UTF-8
  keeps its signature: `init_data_utf16_explicit_keeps_mark`, `init_data_utf8_byte_order_mark`.
- An odd number of bytes and a lone surrogate in UTF-16: `init_data_utf16_odd_length`,
  `init_data_utf16_lone_surrogate`.
- Which UTF-8 sequences are refused (truncated, overlong, surrogate, above U+10FFFF):
  `init_data_utf8_malformed`, `init_data_invalid_utf8`, `init_bytes_invalid`.
- A byte above 0x7F as ASCII, every byte as Latin-1, and a byte Windows-1252 leaves undefined:
  `init_data_ascii_high_bit`, `init_data_latin1`, `init_data_windows_1252`.
- A zero byte in `init(data:encoding:)`: `init_data_embedded_nul`.

`lengthOfBytes(using:)`, `maximumLengthOfBytes(using:)`, `canBeConverted(to:)`
- The value of the estimate, whether it depends on the content, and what it is for a receiver
  the encoding cannot hold: `maximumLengthOfBytes_utf8`, `maximumLengthOfBytes_utf16`,
  `maximumLengthOfBytes_utf32`, `maximumLengthOfBytes_single_byte`,
  `maximumLengthOfBytes_content_independent`, `maximumLengthOfBytes_unconvertible`.
- `"e\u{301}"` converts to ISO Latin 1 in one byte and cannot convert to ASCII
  (`canBeConverted_decomposed`, `lengthOfBytes_decomposed`).
- `"\u{3042}\u{1F600}"` is convertible to non-lossy ASCII
  (`canBeConverted_non_lossy_ascii`). The maximum byte count is six per UTF-16 unit
  for the ASCII inputs of `maximumLengthOfBytes_every_encoding` (X2).

`caseInsensitiveCompare(_:)`, `compare(_:options:range:locale:)`
- The order without options and without a locale (by code unit, or a collation in which
  lowercase and uppercase interleave), also for digits and punctuation: `compare_case_order`,
  `compare_case_order_other`.
- Whether sharp s equals "ss", and whether canonically equivalent strings are equal, without
  case: `caseInsensitiveCompare_sharp_s`, `caseInsensitiveCompare_canonical`.
- `numeric` with leading zeros, signs, decimal points, and numbers beyond 64 bits:
  `compare_numeric_leading_zeros`, `compare_numeric_signs_and_points`, `compare_numeric_large`.
- `diacriticInsensitive`, `widthInsensitive`, and `forcedOrdering`, which [cmp] does not list:
  `compare_diacritic_insensitive`, `compare_width_insensitive`, `compare_forced_ordering`.
- An empty range: `compare_range_empty`.
- With `caseInsensitive`, `I` compares equal to U+0131 for `tr`, `trv_TW`, `azb_IR` and `az`,
  and sorts before it for `tk` and `en_US` (`compare_locale_turkic_codes`, E18).
- Without a locale, ä sorts after z as it does in Swedish (`compare_locale`, E7).
- A scalar outside the BMP against a BMP character above the surrogates: `compare_non_bmp`.

`commonPrefix(with:options:)`
- Whether a prefix can end inside a grapheme cluster or a surrogate pair:
  `commonPrefix_partial_grapheme`, `commonPrefix_shared_high_surrogate`.
- `literal` on canonically equivalent prefixes: `commonPrefix_literal`.

`folding(options:locale:)`
- No options (identity, or a normalization): `folding_no_options`.
- The direction of width folding for half-width katakana and the ideographic space:
  `folding_width`.
- Sharp s and final sigma under case folding: `folding_sharp_s`, `folding_final_sigma`.
- Diacritics outside Latin, and whether removing them keeps the case:
  `folding_diacritic_non_latin`, `folding_diacritic_keeps_case`.
- Options other than the three documented ones: `folding_other_options_ignored`.
- Both nil and `en_US` fold I to `i` and U+0130 to `i` followed by U+0307
  (`folding_locale_turkish`, `folding_locale_turkish_capital_dot`, E7 and E18).
- With `caseInsensitive`, `I` folds to U+0131 for `trv_TW` and `azb_IR` and to `i` for `tk`
  (`folding_locale_turkic_codes`, E18).

`appending(_:)`
- Whether a combining mark or a second regional indicator joins the receiver's last character:
  `appending_combining_mark`, `appending_regional_indicators`.

`enumerateLines(invoking:)`, `lineRange(for:)`, `paragraphRange(for:)`
- Whether a final terminator yields a last empty line, and what the empty string and a lone
  newline yield: `enumerateLines_trailing_newline`, `enumerateLines_empty_string`,
  `enumerateLines_only_newline`.
- LF followed by CR; vertical tab and form feed, which [lineStart] does not list:
  `enumerateLines_lf_then_cr`, `enumerateLines_vertical_tab_form_feed`.
- An empty range at a line start, before a terminator, at the end after a final terminator,
  at the end of an unterminated last line, and in the empty string: `lineRange_empty_range`,
  `lineRange_at_terminator`, `lineRange_end_index`, `lineRange_empty_string`,
  `paragraphRange_end_index`, `paragraphRange_empty_string`.
- An index between CR and LF: `lineRange_between_cr_and_lf`.
- Whether U+0085 ends a paragraph ([paraRange] does not list it, [lineStart] lists it for
  lines): `paragraphRange_next_line_character`.
- A `Substring` whose first line starts before the slice: `lineRange_substring_receiver`.

Normalization
- Ordering of several combining marks, composition exclusions, singletons, Hangul, and
  characters with only a compatibility mapping in the canonical forms: the pages name the form
  and no more, so every probe of the four groups settles a detail of the Unicode data in use;
  the ones that differ between Unicode versions or implementations are
  `precomposedCanonical_composition_exclusion`, `decomposedCanonical_mark_order`,
  `decomposedCompatibility_voiced_kana`, `precomposedCompatibility_roman_and_squared`.
- Whether Swift's `==` sees the results as equal to the receiver: `normalization_swift_equality`.

`enumerateSubstrings(in:options:_:)`
- An empty option set enumerates lines (`enumerateSubstrings_no_options`, E1).
- `can't`, `a_b` and `3.5` each form one word. The hyphen splits `re-do` and the at sign
  splits `x@y.z` into `x` and `y.z` (`enumerateSubstrings_words_apostrophe_hyphen`).
  Input without words gives no calls (`enumerateSubstrings_no_words`).
- Sentences include trailing whitespace in both ranges (`enumerateSubstrings_sentences`, E2).
- The range can cut words at both ends (`enumerateSubstrings_range_cuts_word`). An empty
  range or empty string gives no calls (`enumerateSubstrings_empty_range`,
  `enumerateSubstrings_empty_string`).
- Under `reverse` the enclosing ranges still include following separators
  (`enumerateSubstrings_reverse_words`, E2).
- CR and LF form separate pieces (`enumerateSubstrings_composed_characters`).

`applyingTransform(_:reverse:)`
- Unknown identifiers return nil in either direction (`transform_unknown_identifier`,
  `transform_unknown_identifier_reverse`). The ICU identifier `Any-Upper` keeps that raw value
  and maps `mixed Case` to `MIXED CASE` (`transform_icu_identifier`).
- In reverse, `stripDiacritics` leaves `cafe` unchanged and `stripCombiningMarks` maps
  U+0065 U+0301 to U+00E9 (`transform_reverse_of_one_way`).
- `toLatin` maps `Αθήνα` to `Athḗna`, `Москва` to `Moskva` and `スシ` to `sushi`
  (`transform_to_latin`). `latinToKatakana` maps `sushi` to `スシ` and back
  (`transform_latin_to_katakana`).
- The four direct string results in E9 complement the checks in `transform_strip_diacritics`,
  `transform_to_xml_hex`, `transform_fullwidth_to_halfwidth` and `transform_hiragana_to_katakana`.

Format initializers
- Width 6 on `%@` adds no padding to either two-letter string with or without
  left alignment (`format_object_width`). A final percent sign disappears
  (`format_trailing_percent`).
- `%d` of 0x1_0000_0002 prints 2 (`format_int_as_32_bit`). A positional argument
  can be reused (`format_positional` records `5 5 6`). Star widths 6 and 4 give
  `[    42][7   ]` (`format_star_width`).
- `%d` of 1234567 prints `1234567` with nil, `1,234,567` with en_US and
  `1.234.567` with de_DE (`format_locale_integer_grouping`). With ar_EG, 123 and
  4.5 print as `١٢٣ ٤٫٥` (`format_locale_digits`). An NSNumber holding 1234.5
  prints as `1.234,5` with de_DE and `1234.5` with nil (`format_locale_object_number`).
  `format_locale_decimal_separator` records `1234.50` with en_US_POSIX, `1.234,50` with de_DE,
  and `1 234,50` with fr_FR (U+202F grouping).
- Localized decimal and scientific conversions use the ICU setup from `__CFStringFormatLocalizedNumber` in Apple's
  [CFString.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFString.c).
- With nil locale, rounding 0.5 through 3.5 in steps of one to zero decimal
  places gives `0 2 2 4` (`format_float_rounding`). The lowercase forms include
  `nan inf -inf -0.000000`, the uppercase ones `NAN INF -INF`
  (`format_float_special_values`). A Float holding 0.1 prints as `0.1000000015`
  at ten decimal places (`format_float_single_precision`).
- What the flags, width and precision give together with a locale's separators. Each probe asks
  `de_DE` and `fr_FR`. `+` and space on either sign: `format_locale_sign_flags`; negative values
  without a flag: `format_locale_negative_values`; whether a width counts the grouping
  separators, with and without `-`: `format_locale_width`; whether the zeros of the `0` flag are
  grouped: `format_locale_zero_padding`. In `format_locale_star_width`, a width of 12 passed to
  `%*d` pads the grouped result and a width of −12 leaves it unpadded in both locales.
  The explicit `%-12d` in `format_locale_width` pads on the right.
  `#`: `format_locale_alternate_form`.
- Precision with a locale, and whether the digits it pads an integer with are grouped:
  `format_locale_integer_precision`; rounding, halves included, of `%f`:
  `format_locale_float_precision`.
- `%e`, `%E`, `%g` and `%G` with a locale (the separator, the exponent's form, the switch between
  the two forms): `format_locale_exponent`, `format_locale_general`; NaN, the infinities and
  negative zero: `format_locale_special_values`.
- Whether `%a` and `%A` under a locale take its decimal separator (also the bare one that `#`
  leaves) and its digits, or keep the printf text that a `nil` locale gives:
  `format_locale_hex_float`.
- Whether `%u` and the length modifiers group, and whether `h` and `hh` still truncate:
  `format_locale_unsigned`, `format_locale_length_modifiers`; `%x`, `%X`, `%o`, `%c` and `%C`
  under a locale: `format_locale_hex_octal_character`.
- `%s` of `bytes` with width 8 adds three spaces on the requested side and
  precision 2 gives `by` (`format_c_string`). Two `%C` fields for U+3042 and
  U+00E9 give `あé` (`format_characters`).
- The decimal and grouping separators of Swiss French with Latin digits
  (`fr_CH@numbers=latn`), recorded with their scalar values:
  `format_locale_swiss_french_separators`.
- The localized unsigned results match sign extension after narrowing, followed by
  interpretation as an unsigned 64-bit value. `format_locale_unsigned` records
  `18.446.744.073.414.584.320` for `%u` of `UInt32(4000000000)` in `de_DE`.
  `format_locale_unsigned_negative` records `18,446,744,073,709,551,615` for each of
  `%hhu`, `%hu` and `%u` of `Int32(-1)` in `en_US`. With a nil locale it records
  `255`, `65535` and `4294967295`, respectively. Against the toolchain's Foundation on
  Linux, which judges this area while `conformance/TARGET_AREAS.txt` does not list it, both
  probes FAIL (`tools/conform --filter Foundation/String/<name>`): `%u` there prints a signed
  value (`-294.967.296`, `-1`). The goldens are the simulator's and the probes stand; the
  difference is the toolchain's and says nothing about the Nashi target.
- Whether a localized number longer than 768 UTF-16 code units keeps the locale's separator or
  takes the printf text. Apple's
  [CFNumberFormatter.c](https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/CoreFoundation/CFNumberFormatter.c)
  moves such a result to a larger buffer and formats it again, and each probe asks for one in
  `de_DE`: `format_locale_long_precision`, `format_locale_long_width`.

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), and a probe may not depend on
the current locale (PROMPT.md §7.1), so these stay open; the implementation may do whatever the
documentation permits (PROMPT.md §3):

- For `replacingOccurrences`, try `^a` on `Aa` with `regularExpression`, `caseInsensitive`
  and `anchored` together. Try `a+` on `aa á ａ a+` with `regularExpression` and each of
  `backwards`, `literal`, `diacriticInsensitive`, `widthInsensitive`, `numeric` and
  `forcedOrdering` separately. Nashi leaves all these combinations unimplemented.
- Ranges outside the receiver, for which the `NSString` pages name a range exception.
- `padding` with an empty pad string when the result is longer, with a start index outside the
  pad string, or with a negative length.
- A format string with more specifiers than arguments, or with a specifier of the wrong kind
  for its argument.
- Floating-point specifiers in `init(format:_:)` and `init(format:arguments:)`: whether they
  read the current locale is exactly what the two pages disagree about, and the current locale
  is not an input a probe may use. All floating-point probes pass `locale:` explicitly.
- `addingPercentEncoding` returning `nil`: the page allows it, but no valid Swift string is
  known to cause it.
- `enumerateSubstrings` with `localized`, and mutation of the string during enumeration.
- `compare` and `range(of:)` with `Locale.current`.

## Probes

Public probes cover the encoding tables (`shift_jis_*`, `euc_jp_*`, `windows_1252_*` and
`macOSRoman_*`) and byte count bounds (`maximumLengthOfBytes_every_encoding`). E6, E15 and E19
give the lossy conversion results.

The public set has 657 probes (495 when the area was first written; the later ones record
the encodings, transforms and percent sets the memo cites by name, locale-dependent casing,
comparison, search, number formatting, the input classes the holdout covered alone, and the
localized format conversions listed above). On the item branch,
`make conform FILTER=Foundation/String` reported **637/637 PASS** on the Nashi target on
2026-12-12, before the localized format probes from `main` joined the set; the full set has
not been judged together since. Every one of the 41 entries has one compile
probe (`compile_*`, PROMPT.md §7.5 item 2; `api-docs` names it under `compileProbe`). A member
of `StringProtocol` is bound to a function type or key path on `String` and on `Substring`,
with a `Substring` argument where the declaration is generic over the argument, which only a
declaration on the protocol with that generic parameter accepts; a member with default
arguments is also called without them. Each of the 35 members and initializers has at least
three behavior probes (normal, boundary, interaction with another API such as `Substring`,
`CharacterSet`, `Data`, or `Locale`). The six type entries have only their compile probe.

The holdout repeats the groups of the public set with other inputs: every holdout probe has a
public probe of the same member and the same kind of case. It also holds two compile probes
that use several members together.

Conventions of the probes:

- A compile probe records at least one value because a probe that records nothing stops the run.
- Text outside ASCII is usually written with `\u{...}` escapes, and results whose normalization form or
  code points matter are recorded as the list of their scalar values in hexadecimal, so that
  neither the source file nor the JSON document can change the form.
- A `Range<String.Index>` is recorded as its two UTF-16 offsets in the whole string, `nil` as
  JSON null; `Data` as a list of byte values; a `ComparisonResult` as its raw value.
- Locales are always given by identifier (`en_US_POSIX`, `en_US`, `de_DE`, `fr_FR`, `sv_SE`,
  `tr_TR`, `ar_EG`, and a few more in the holdout) or as `nil`; no probe reads the current
  locale, the time zone, the clock, or the file system.

## Declarations

### Linux baseline

Before the move to the target, this was a baseline area (PROMPT.md §7.6). With no
`Foundation` target in `Package.swift`, the probes judged the Linux toolchain's Foundation.
The oracle's build checks the names and types in the compile probes.

The 26 String failures in the 2026-11-25 baseline in `docs/known-gaps.md` were on the
toolchain's Foundation. The target run under “Probes” includes all 26 cases with
`Foundation/String` listed in `conformance/TARGET_AREAS.txt`.

### The target (item `Foundation/String`, 2026-12-08)

On the target, `Foundation` is Nashi's module, which exports swift-foundation (ADR-0041,
`ThirdParty/swift-foundation`, tag swift-6.4.3-RELEASE, Apple's official OSS) built without
`FOUNDATION_FRAMEWORK` and without `FOUNDATION_ICU_STRING_COMPARE`
(`Sources/ObjCRuntime/build-frameworks`, the options it passes). What each of the 84 entries (and the 10 added later, above)
resolves to there:

- From swift-foundation, read in its sources and not declared again (a second declaration would
  make a call ambiguous): `StringProtocol.capitalized`, `data(using:allowLossyConversion:)` (also
  on `String` itself, from iOS 18), `components(separatedBy:)` with a string, `lineRange(for:)`,
  `paragraphRange(for:)` (`FoundationEssentials/String/StringProtocol+Essentials.swift`);
  `String.init(data:encoding:)`, `init(bytes:encoding:)` (`String+IO.swift`); `String.Encoding`
  (`String+Encoding.swift`); `String.CompareOptions` (`String+Essentials.swift`), where it is a
  struct and not the typealias of [S]; `NSString.CompareOptions` is Nashi's alias of it
  (`Foundation/NSString`, K3 of that memo). The members of `rangeOfCharacter`,
  `addingPercentEncoding`, `removingPercentEncoding` and the `CompareOptions` alias in those
  files are behind `FOUNDATION_FRAMEWORK`, and the public `compare(_:options:range:locale:)` of
  `StringProtocol+Stub.swift` behind `FOUNDATION_ICU_STRING_COMPARE`; they are not built.
- Already Nashi's: `init(format:_:)` and `init(format:arguments:)`
  (`Sources/Foundation/Bridge/StringFormat.swift`), and `CharacterSet` with `init()`,
  `init(charactersIn:)`, `whitespaces`, `whitespacesAndNewlines`, `decimalDigits`, `letters`
  (`Foundation/NSString`, D74 of that memo). Canonical decomposition
  (`decomposedStringWithCanonicalMapping`) comes from
  `ThirdParty/swift-foundation/Sources/Foundation/StringNormalization.swift` (Foundation/URL, N-E).
- Declared and implemented by this item (`Sources/Foundation/String/StringProtocolMembers.swift`,
  `CharacterSet.swift`, `CFStringMembers.swift` and `StringPercentEncoding.swift`):
  - on `StringProtocol`: `components(separatedBy:)` with a `CharacterSet`,
    `trimmingCharacters(in:)`, `replacingCharacters(in:with:)`,
    `rangeOfCharacter(from:options:range:)`, `padding(toLength:withPad:startingAt:)`,
    `addingPercentEncoding(withAllowedCharacters:)`, `removingPercentEncoding`,
    `caseInsensitiveCompare(_:)`, `compare(_:options:range:locale:)`,
    `commonPrefix(with:options:)`, `folding(options:locale:)`, `lengthOfBytes(using:)`,
    `maximumLengthOfBytes(using:)`, `canBeConverted(to:)`, `appending(_:)`,
    `enumerateLines(invoking:)`, the other three normalization properties,
    `enumerateSubstrings(in:options:_:)`, `applyingTransform(_:reverse:)`;
  - on `String`: `init(format:locale:_:)`, `init(format:locale:arguments:)`;
  - `NSString.EnumerationOptions`, a struct conforming to `OptionSet`, `Sendable` and
    `BitwiseCopyable` (with them `Equatable`, `RawRepresentable`, `SetAlgebra`,
    `ExpressibleByArrayLiteral`, `SendableMetatype`, as [EnumOpt] lists), `@frozen` as an
    imported C option set is (a resilient struct that states `BitwiseCopyable` makes the
    compiler of a client fail), with a stored `rawValue: UInt`, `init(rawValue:)` and the eight
    constants of [EnumOpt]; and the alias `String.EnumerationOptions` of it. The page of each
    constant gives iOS 2.0 and no value (E1 below).
  - on `StringProtocol` also `range(of:options:range:locale:)` and
    `replacingOccurrences(of:with:options:range:)`, which `Bridge/StringMembers.swift` held
    without options before.
  - `StringTransform`, a struct conforming to `Hashable`, `RawRepresentable` and `Sendable`,
    with a stored `rawValue: String`, `init(_:)`, `init(rawValue:)` (both iOS 2.0, no
    description) and the eight constants the probes use: `stripDiacritics`,
    `stripCombiningMarks`, `toLatin`, `toXMLHex`, `toUnicodeName`, `latinToKatakana`,
    `hiraganaToKatakana`, `fullwidthToHalfwidth` (iOS 9.0; each page names the Core Foundation
    transform constant it equals, and those of `toXMLHex`, `latinToKatakana`,
    `hiraganaToKatakana` and `fullwidthToHalfwidth` say the transform can be reversed). The
    pages declare the constants as `static let`; Nashi declares them as read-only static
    properties, which a client uses the same way. The other eight constants of [ST]
    (`latinToArabic`, `latinToCyrillic`, `latinToGreek`, `latinToHangul`, `latinToHebrew`,
    `latinToHiragana`, `latinToThai`, `mandarinToLatin`; iOS 9.0, each page at
    `https://developer.apple.com/documentation/foundation/stringtransform/<name in lowercase>`,
    fetched 2026-12-08) are declared the same way, with the raw value and ICU identifier of
    their Core Foundation constant in `__CFStringTransformNameMap` (the raw values the oracle
    records, Y2). [ST], fetched 2026-12-08,
    lists sixteen constants; it has no `toNumericName`, and its page
    `.../stringtransform/tonumericname` does not exist, so Nashi does not declare it.
  - on `CharacterSet`: `urlQueryAllowed`, `urlPathAllowed`, `urlUserAllowed`,
    `urlPasswordAllowed`, `urlHostAllowed`, `urlFragmentAllowed`, `alphanumerics`, `newlines`
    (static), `inverted` and `contains(_:)` (iOS 8.0). Pages, fetched 2026-12-08, each at
    `https://developer.apple.com/documentation/foundation/characterset/<name in lowercase>`:
    the six URL sets are the characters a URL allows in the query, path, user, password, host
    and fragment component. The page gives L*, M* and N* for `alphanumerics`, but the
    simulator excludes the Todhri letters (Y5). `newlines`
    is the newline characters (the page's list of them did not survive the page's rendering);
    `inverted` is a copy holding every character the receiver does not; `contains(_:)` tells
    whether the set holds a scalar.

Pages fetched 2026-12-08 for the declarations above, one per request:
`https://developer.apple.com/documentation/foundation/nsstring/enumerationoptions` and each of
its constants and `init(rawValue:)`; `https://developer.apple.com/documentation/foundation/stringtransform`,
its `init(_:)`, `init(rawValue:)` and the eight constants; `https://developer.apple.com/documentation/foundation/characterset`
and the ten members. `StringTransform.rawValue` and `NSString.EnumerationOptions.rawValue` have
no page of their own; api-docs cites the requirement of `RawRepresentable`.

How the target's members work (2026-12-08). Each member works on the UTF-16 code units of the
receiver, and its indexes are UTF-16 offsets from the receiver's start, as Apple's overlay of
the string class has it (swiftlang/swift, `stdlib/public/Darwin/Foundation/NSStringAPI.swift`,
release 5.4); `THIRD_PARTY_NOTICES.md` records the sources. The shared comparison code,
`CFStringMembers.swift` and `StringICU.swift` live under `ThirdParty/swift-corelibs-foundation/Sources/Foundation/`.
The unlocalized comparison and percent-encoding files live under `ThirdParty/swift-foundation/Sources/Foundation/`.

- The string class's engines (`Foundation/NSString`): `components(separatedBy:)` with a set,
  `trimmingCharacters(in:)`, `replacingCharacters(in:with:)`, `rangeOfCharacter`,
  `caseInsensitiveCompare(_:)`, `commonPrefix(with:options:)` (composed character sequences, or
  Unicode scalars with `literal`), `folding` (CFStringFold: the clusters folded with only the
  case, diacritic and width options), `replacingOccurrences` without `regularExpression`, and
  `compare` and `range(of:)` with a locale.
- swift-foundation's comparison and search (`Substring._unlocalizedCompare(other:options:)`
  and `Substring._range(of:options:)`, `StringUnlocalizedComparison.swift`): `compare` and
  `range(of:)` without a locale. The string class's order contradicts two goldens and its
  search two more, which this order and search give: `compare_locale` (`noLocale`: `"\u{E4}"`
  after `"z"`), `compare_non_bmp` (`literalEmojiVsBMP`: U+1F600 after U+FF5E), and
  `range_partial_grapheme` (`markOnly` null), `range_zwj_sequence` (`firstPerson` null).
- ICU (`StringICU.swift`, linked from `_FoundationICU`): `applyingTransform` (each constant's
  raw value is its Core Foundation constant name and stands for the ICU identifier of
  `__CFStringTransformNameMap`), word and sentence pieces of `enumerateSubstrings`, the
  collator of a comparison with a locale (`__CompareTextDefault`), `regularExpression`, NFC, NFKC
  and NFKD (each character with the marks after it normalized on its own, as
  CFStringNormalize does), and the numbers of a format with a locale
  (`__CFStringFormatLocalizedNumber`).
- Encodings: `lengthOfBytes`, `maximumLengthOfBytes` (the length in UTF-16 code units times 3
  for UTF-8, 2 for UTF-16, 4 for UTF-32, 6 for non-lossy ASCII, as
  `CFStringGetMaximumSizeForEncoding` in `CFString.c` does; 2 for Shift JIS and 3 for Japanese
  EUC, where the simulator contradicts that function's default of 1 (E12, E14); 1 for the
  others, Windows Latin 1 among them),
  `canBeConverted`; Windows Latin 1 from the tables of `CFBuiltinConverters.c`; Shift JIS and
  Japanese EUC by the tables the oracle recorded whole (E15), so Japanese EUC writes ASCII,
  JIS X 0201 kana and JIS X 0208 (E13) and rejects 0x8F as a lead byte (E14, E15). The encodings
  of one byte per character compose a letter with its marks where that gives one character of
  the encoding. swift-foundation hands what it has no code for to
  `_cfStringEncodingConvert` and `_cfMakeStringFromBytes`, which Nashi's `Foundation` replaces
  (`@_dynamicReplacement`); on the target it also hands ISO Latin 1, Mac OS Roman and Japanese
  EUC to the first, and Mac OS Roman and Japanese EUC to the second
  (`ThirdParty/swift-foundation/README.md`, `string-data-cf-encodings`): upstream's own table reads byte 0x80 of
  Mac OS Roman as U+00A0, where the simulator reads U+00C4 (`macOSRoman_decode_single_bytes`),
  and upstream hands Japanese EUC to an ICU converter, which on the target read no input of
  `euc_jp_decode_single_bytes` as text, ASCII included.
- `String` conforms to `CVarArg` by the string object it bridges to, autoreleased.

Answered by the oracle run (public goldens), as the implementation uses them:

- E1. `NSString.EnumerationOptions` raw values: those of swift-corelibs-foundation
  `Sources/Foundation/NSString.swift` (by lines 0, paragraphs 1, composed sequences 2, words 3,
  sentences 4, reverse 1 << 8, substring not required 1 << 9, localized 1 << 10), which the
  oracle records (Y1: `enumerationOptions_raw_values`, `enumerationOptions_raw_empty`,
  `enumerationOptions_raw_combination`). So `[]` is by lines: `enumerateSubstrings_no_options` records two lines,
  and `enumerateSubstrings_default_options` one call with the line `"b c"`; the Swift page's
  "once with the range" is the by-lines piece of a text without a terminator.
  `compile_option_typealiases_other_members` compiles with both namespaces in use alongside
  `String.Encoding.utf16` and `StringTransform.toLatin`. It records 68 for `[.numeric, .backwards]`
  and 516 for `[.bySentences, .substringNotRequired]`.
- E2. Pieces are found in the text of the range alone, and the enclosing range of the first
  piece starts at the range's start, of a word ends at the next word
  (`enumerateSubstrings_range`, `_range_cuts_word`, `_words_enclosing`, `_paragraphs_range`,
  `_closed_range`); `reverse` gives the forward pieces backwards with the same enclosing ranges
  (`enumerateSubstrings_reverse_words`); a sentence keeps its trailing space
  (`enumerateSubstrings_sentences`); CR LF is two composed character sequences
  (`enumerateSubstrings_composed_characters`); words are ICU's words, numbers and `a_b` included
  (`enumerateSubstrings_words_apostrophe_hyphen`).
  - In `enumerateSubstrings_words_punctuation_other` the words are `one`, `two`, `three` and
    `four`. The enclosing ranges are `0..<7`, `7..<13`, `13..<23` and `23..<28`. The first includes
    the opening bracket, the second includes the quote before `three` and the third includes
    the hyphen before `four`.
  - The sentence and enclosing ranges coincide. Both include the full runs of one, two and
    three spaces after `!`, `?` and `.` respectively (`enumerateSubstrings_sentences_exclaim`)
    and the newline after `?` (`enumerateSubstrings_sentences_blank_runs`).
  - Setting `stop` in reverse order ends enumeration with that call. The first sentence
    alone is `"Three."` and the first two words are `"Three"` and `"Two"`
    (`enumerateSubstrings_stop_reverse_sentences`).
- E3. `regularExpression` ignores `backwards` (`range_regex_backwards`: the first match), finds
  an empty match (`range_regex_empty_match`), replaces every empty match
  (`replacing_regex_empty_match`), with `anchored` replaces only matches that follow on from the
  start (`replacing_regex_anchored`), leaves the string as it is for a pattern ICU refuses
  (`replacing_regex_invalid_pattern`), and reads `$n` in the template
  (`replacing_regex_template`).
- E4. `urlPathAllowed` holds `;` (`percent_add_path`), as swift-foundation's mask says and
  `kURLPathAllowedCharacters` of `CFURLComponents_URIParser.c` does not: the simulator follows
  swift-foundation, whose masks Nashi takes for all six sets; `urlHostAllowed` escapes `:` and
  `/` (`percent_add_host`). The path set's mask allows `:`, but a lone `:` is escaped
  (`percent_set_ascii_urlPathAllowed` has no 58): Nashi takes the rule of
  `URLEncoder.percentEncode(path:)` in swift-foundation `URLEncoder.swift`, which escapes every
  `:` before the first `/` and writes the rest by the mask. The host set, for a string that
  starts with `[` and ends with `]`, keeps the two brackets and writes what is between them by
  the user set and `:` (`percentEncode(host:)`, `hostIPvFuture` of `URLParser.swift`). The oracle
  confirms both rules (formerly X11). `a:b/c:d` becomes `a%3Ab/c:d`, `a/b:c` stays unchanged
  and `a:b:c` becomes `a%3Ab%3Ac` (`percent_path_colon_before_slash`,
  `percent_path_colon_after_slash`, `percent_path_colon_without_slash`). The host set keeps
  `[::1]`, turns `[[x]]` into `[%5Bx%5D]` and turns `[::1` into `%5B%3A%3A1`
  (`percent_host_bracketed`, `percent_host_brackets_unpaired`).
- E5. `precomposedStringWithCompatibilityMapping` does not compose U+FF76 U+FF9E to U+30AC and
  is not idempotent (`precomposedCompatibility_voiced_kana`, `normalization_idempotent`).
- E6. Lossy ISO Latin 1 writes `?` for U+0159 and U+4E2D (`data_iso_latin1_lossy`), U+0416
  and U+FB01 (`data_isoLatin1_lossy_cyrillic_ligature`). In `data_latin1_lossy_other`
  `"\u{153}x\u{2122}\u{E9}"` gives bytes [63, 120, 63, 233], preserving the encodable
  characters and substituting once each for U+0153 and U+2122. Strict conversion of
  `"\u{153}x"` returns nil. Windows Latin 1 also writes `?` for the unencodable BMP
  characters and two for the emoji (`data_lossy_windows_1252`). See E15 for Japanese encodings.
- E7. With `tr_TR`, capital I folds to dotless small i and a case-insensitive search for U+0131
  finds the I at UTF-16 offset 1 of `"DIYARBAKIR"`; with `en_US` and without a locale it does neither
  (`folding_locale_turkish`, `range_locale_turkish`). See E18 for other language codes.
  Both ä and å sort after z with no locale or with `sv_SE`, and before z with `en_US`
  (`compare_locale_swedish_a_umlaut`, `compare_locale_swedish_a_ring`). With `de_DE`,
  ä sorts before z (`compare_locale`).
- E8. A format with a locale groups the integer digits and uses the locale's digits and
  separators (`format_locale_integer_grouping`, `format_locale_digits`,
  `format_locale_decimal_separator`), and `%@` of a number uses the locale
  (`format_locale_object_number`). With `de_DE`, both the argument array and the
  variadic initializer give `0,50|12` for `%.2f|%d` with 0.5 and 12
  (`format_locale_arguments_matches_variadic`).
  - For 1234.5 with `%.2f`, `en_US_POSIX` gives `1234.50`, `de_DE` gives `1.234,50`
    and `fr_FR` groups with U+202F before `234,50` (`format_locale_decimal_separator`).
    The same field in `sv_SE` groups with U+00A0. In `es_ES`, 0.5 with `%.3f`
    gives `0,500` (`format_locale_other_separators_public`).
  - For 9876543 with `%ld`, `de_AT` gives `9.876.543` and `en_IN` gives `98,76,543`
    (`format_locale_other_separators_public`).
- E9. With `reverse: false`, `stripDiacritics` maps `café Zoë` to `cafe Zoe`
  (`applyingTransform_stripDiacritics_basic`), `toXMLHex` maps `aé` to `a&#xE9;`
  (`applyingTransform_toXMLHex_basic`) and `fullwidthToHalfwidth` maps `ＡＢＣ１２３`
  to `ABC123` (`applyingTransform_fullwidthToHalfwidth_basic`). With `reverse: true`,
  `hiraganaToKatakana` maps `カタカナ` to `かたかな` (`applyingTransform_hiraganaToKatakana_reverse`).
  This agrees with the reverse scalar sequence in `transform_hiragana_to_katakana`, where
  the forward call comes first. Nashi initializes the ICU registry before opening a
  transliterator because the toolchain's ICU can refuse a first reverse call otherwise.
- E10. (first listed as X3) `caseInsensitiveCompare(_:)`, `commonPrefix(with:options:)` and
  `replacingOccurrences` without `regularExpression` use the string class's engines, `compare` and `range(of:)` without
  a locale swift-foundation's; a probe recording `"\u{E4}".caseInsensitiveCompare("z")` and
  `"e\u{301}x".replacingOccurrences(of: "\u{301}", with: "-")` tells which engine each uses.
  Oracle answers: `"\u{E4}".caseInsensitiveCompare("z")` is `-1` and the reverse `1`
  (`caseInsensitiveCompare_umlaut_before_z`); `"e\u{301}".caseInsensitiveCompare("E")` is `1`
  and the reverse `-1` (`caseInsensitiveCompare_partial_grapheme`);
  `"e\u{301}x".commonPrefix(with: "E\u{302}y", options: .caseInsensitive)` is empty
  (`commonPrefix_partial_grapheme_case_insensitive`); `"e\u{301}x".replacingOccurrences(of:
  "\u{301}", with: "-")` is `e - x` (`replacing_lone_mark_target`); replacing U+1F468 in
  U+1F468 U+200D U+1F469 gives `- U+200D U+1F469` (`replacing_zwj_sequence_part`); replacing
  `"e\u{301}"` in `"a\u{E9}b"` gives `a - b` (`replacing_canonical_equivalent`);
  `"e\u{301}".compare("e")` is `1` and the reverse `-1` (`compare_partial_grapheme_receiver`);
  `"\u{E4}".compare("z")` is `1` and the reverse `-1` (`compare_umlaut_no_locale`). Nashi's
  engines named above give the same answers, so it keeps them.
- E11. (first listed as X9) `%u` (and `%hu`, `%hhu`, `%lu`) with a locale:
  `__CFStringAppendFormatCore` of `CFString.c` reads every integer argument as signed and hands the signed 64-bit value to the
  number formatter; without a locale `%u` stays the C library's unsigned conversion
  (`format_32_bit_limits`).
  Oracle answers: the simulator contradicts the signed reading. With `en_US`, `%u` of
  `-1 as Int32` and `%lu` of `UInt.max` are both written `18,446,744,073,709,551,615`, grouped
  by the locale; `%u` of `7 as Int32` is `7`; without a locale `%u` of `-1 as Int32` is
  `4294967295` (`format_locale_unsigned_negative`).
  With `en_US`, both `%hu` and `%hhu` write `-1` as `18,446,744,073,709,551,615` and
  `-2` as `18,446,744,073,709,551,614`. With arguments 65537 and 257 respectively they
  write `1 1` (all arguments `Int32`, `format_locale_short_unsigned`). Nashi truncates
  to the modifier's width, sign-extends to 64 bits and formats those bits as unsigned.
- E12. (first listed as X10) `maximumLengthOfBytes(using:)` for Shift JIS and Windows Latin 1:
  Nashi first took the length in UTF-16 code units, the default of
  `CFStringGetMaximumSizeForEncoding` in `CFString.c`.
  Oracle answers: the simulator contradicts that for Shift JIS. It is twice the UTF-16 length
  for Shift JIS (`"\u{3042}a"` gives 4, `"abc"` 6) and the UTF-16 length for Windows Latin 1
  (`"\u{3042}a"` gives 2) (`maximumLengthOfBytes_shift_jis`). Nashi now takes these answers.
- E13. `canBeConverted(to: .japaneseEUC)`: Oracle answers: true for `"\u{3042}\u{30AB}"`
  (JIS X 0208 kana), U+03B1 (JIS X 0208 Greek) and `"abc"`, false for U+00E9
  (`canBeConverted_euc_jp_kana`). U+30A2 and `"abc"` are convertible, U+1F600 is not
  (`canBeConverted_japanese_euc_other`). U+00E9 is in JIS X 0212 alone, so the simulator's Japanese EUC
  does not write code set 3; Nashi writes the code sets 0 to 2 only. That code set 2 (JIS X 0201
  kana, byte 0x8E) is written is settled by E14.

- E14. (first listed as X12) Japanese EUC beyond E13: Oracle answers: U+FF71 alone and
  `"\u{FF71}\u{FF72}\u{FF73}"` can be converted, as can U+30A2
  (`canBeConverted_euc_jp_halfwidth_kana`); `Data([0x8F, 0xAB, 0xB1])` reads as nil, while
  `A4 A2` reads as U+3042 and `8E B1` as U+FF71 (`init_data_euc_jp_code_set_3`);
  `maximumLengthOfBytes(using: .japaneseEUC)` is 6 for `"\u{3042}a"`, 9 for `"abc"` and 0 for
  `""` (`maximumLengthOfBytes_euc_jp`), three times the UTF-16 length, where the simulator
  contradicts the default of 1 of `CFStringGetMaximumSizeForEncoding`. Nashi takes these answers:
  code set 2 is written and read, code set 3 is not read, and the factor is 3.
- E15. Shift JIS and Japanese EUC. The oracle recorded all single bytes
  (`shift_jis_decode_single_bytes`, `euc_jp_decode_single_bytes`) and all 65,536 ordered byte
  pairs per encoding (`shift_jis_decode_pairs_full_*`, `euc_jp_decode_pairs_full_*`). In both
  encodings, if the first byte decodes alone, the result is the two individual characters
  when the second byte also decodes alone, and nil otherwise. For other first bytes, a pair
  gives one scalar or nil.
  - Shift JIS has 191 single bytes and 9,864 pairs that give one scalar. All those pairs
    fall within the rows and columns of `shift_jis_decode_pairs_lead_81_9f` and
    `shift_jis_decode_pairs_lead_e0_fc`.
  - Japanese EUC has 128 single bytes (ASCII) and 14,786 pairs that give one scalar.
    For leads 0xA1 through 0xFE, setting or clearing the high bit of the trail leaves the
    result unchanged, including nil. The 7,137 mappings of `euc_jp_decode_pairs_lead_a1_cf`
    and `euc_jp_decode_pairs_lead_d0_fe` each occur twice. Lead 0x8E gives U+FEC0 plus
    the unsigned trail byte over the entire range 0x00 through 0xFF
    (`euc_jp_decode_pairs_full_80_9f`, extending `euc_jp_decode_pairs_lead_8e`).
    Lead 0xA0 gives U+00A9 for every trail (`euc_jp_decode_pairs_full_a0_bf`).
    No other lead gives a character. With 0x8F followed by two bytes each in 0xA1 through
    0xFE, all 8,836 triples give nil (`euc_jp_decode_code_set_3_lead_a1_cf`,
    `euc_jp_decode_code_set_3_lead_d0_fe`).
  - The oracle also recorded the bytes each BMP scalar is written as, or that it is not
    written (`shift_jis_encode_scalars_*`, `euc_jp_encode_scalars_*`). ICU's converters
    differ for Shift JIS bytes 0x1A, 0x1C and 0x7F, pairs with trail 0x7F, and lead 0x85.
    The two directions are not inverses. Shift JIS writes U+00A2 as 81 91, which reads as
    U+FFE0. Japanese EUC reads 8E 80 as U+FF40 and writes U+FF40 as A1 AE. Nashi keeps
    separate tables in `Sources/Foundation/String/StringJapaneseTables.swift` and expands
    the repeated and consecutive EUC rows in `StringJapanese.swift`.
  - A lossy conversion writes one `?` for each UTF-16 code unit the table does not write,
    two for a character outside the BMP (`data_lossy_shift_jis`, `data_lossy_euc_jp` record
    78 3F 3F 79 for `x\u{1F600}y`). `init_data_shift_jis_extensions` records consecutive
    pairs in order, including 87 40 87 54 as U+2460 U+2160.
- E16. `precomposedStringWithCanonicalMapping` composes two characters of combining class zero
  that compose canonically: U+09C7 U+09BE gives U+09CB, U+0B47 U+0B3E gives U+0B4B, U+0BC6
  U+0BBE gives U+0BCA (`precomposedCanonical_starter_pair`). A Hangul syllable with a trailing
  consonant takes no second one (`precomposedCanonical_hangul_syllable_trailing`). Nashi joins
  a character of class zero to the run before it where the two compose.
- E17. `compare` with a locale and `forcedOrdering` (X5): Oracle answers: with `en_US`, `"a"` and
  `"A"` under `caseInsensitive` are the same without `forcedOrdering` and -1 (the reverse 1)
  with it; `"e"` against `"e\u{301}"` under `diacriticInsensitive` and `forcedOrdering` is -1
  (`compare_locale_forced_ordering`). Nashi follows `CFStringCompareWithOptionsAndLocale` of
  `CFString.c`: with a locale `forcedOrdering` drops `diacriticInsensitive`, and a forced order
  found where the texts are otherwise the same is the locale's collator's from where it was
  found (not after a numeric run); an ASCII difference with a locale is the collator's.
- E18. A search with `tr_TR` and `caseInsensitive` finds `"di"` in `"DI\u{307}Z"` at UTF-16
  offsets 0 to 3, and `"d\u{131}"` nowhere; without a locale neither
  (`range_locale_turkish_i_combining_dot`). Nashi does not stop at two ASCII characters that
  differ where the case of the locale is Turkic, as `CFStringFindWithOptionsAndLocale` does
  not, so capital I with U+0307 after it folds to small i.
  In `İZMİR` the search for `i` matches at `0..<1` with `tr_TR` or `az_AZ` and has no match with
  `en_US` or nil (`range_locale_turkish_capital_dot`). Both U+0130 in that word and
  I followed by U+0307 fold to `i` with `tr_TR` and to `i` plus U+0307 with `en_US` or nil
  (`folding_locale_turkish_capital_dot`, `folding_locale_turkish_i_combining_dot`).
  With `az_AZ` and `az`, `I` folds to U+0131 and U+0130 to `i`. With `az_Latn_AZ`, `I` also
  folds to U+0131 (`folding_locale_azerbaijani`).
  For `tr`, `trv_TW`, `azb_IR`, `az` and `az_Latn_AZ`, case-insensitive folding maps
  `I` to U+0131. For `tk` it gives U+0069 (`folding_locale_turkic_codes`, formerly X8).
  For `trv_TW` and `azb_IR`, `I` and U+0131 compare equal and match over the full string with
  `caseInsensitive` (`compare_locale_turkic_codes`, `range_locale_turkic_codes`, formerly X8).
  Nashi uses a language code starting with `tr` or `az` to select Turkic casing in all three
  operations, following the shared locale handling in Core Foundation's `CFString.c`.
- E19. The Mac OS Roman tables cover every single byte (`macOSRoman_decode_single_bytes`)
  and BMP scalar (`macOSRoman_encode_scalars_0000_02ff`, `macOSRoman_encode_scalars_0300_ffff`).
  Both `é` and `e\u{301}` encode as byte 142, and U+20AC as 219. Strict encoding returns nil
  for U+3042, a lone U+0301 and `q\u{301}` (`data_mac_roman`, `data_mac_roman_precomposed`).
  The byte length is 1 for `e\u{301}` and 0 for U+3042 (`lengthOfBytes_mac_roman`).
  Both `ü` and `u\u{308}` are convertible, as is U+20AC, while U+0416 is unconvertible
  (`canBeConverted_mac_roman_values`). Lossy conversion writes one byte 63 for U+4E2D or
  U+3042 and two for U+1F600 (`data_lossy_mac_roman`).

Not probed (target; X3, X10 and X12 are now E10, E12 and E14), each the documented-permitted choice that
assumes least, and the probe that would settle it:

- X1. `padding` with a negative length, a pad index outside the pad string, or an empty pad
  string where the result is longer: the page names an exception; Nashi traps with
  `nashiUnimplemented`. Settled by no probe (a trap gets no golden).
- X2. For non-lossy ASCII, Nashi counts bytes following `__CFStringEncodeByteStream`
  in swift-corelibs-foundation's `Sources/CoreFoundation/CFStringEncodings.c` at
  swift-6.4.3-RELEASE. Printable ASCII, tab, LF and CR cost one byte, except a backslash
  costs two. The remaining UTF-16 units cost four below 256 and six otherwise, including
  each surrogate. Check `lengthOfBytes` on `"a\u{E9}\u{3042}\\\u{1F600}"`.
  Swift-foundation's `StringProtocol+Essentials.swift` handles `data` separately and
  substitutes a question mark per non-ASCII scalar when lossy. Check the same input
  with lossy conversion. Other encodings outside the list above remain unimplemented.
- X4. With a locale, a width, the flags `-`, `0` and `+`, an integer precision, `%e` and `%g` follow
  `__CFStringFormatLocalizedNumber`; `%@` describes only an `NSNumber` with the locale. Public
  probes settle them: `format_locale_width_flags`, `format_locale_integer_precision`,
  `format_locale_exponent_general` and `format_locale_flags_mixed`. Their goldens are the
  oracle's, and the Core Foundation reading Nashi keeps passes all four.
- X5. A comparison with a locale starts the collator one character before the difference and
  over the marks and punctuation before it (`__extendLocationBackward`), and with `literal` adds
  `__CompareSpecials`. Public probes settle it: `compare_locale_marks_before`,
  `compare_locale_literal`, `compare_locale_punctuation_before`, and the options
  `caseInsensitive`, `diacriticInsensitive`, `numeric` and `forcedOrdering` with a locale in
  `compare_locale_case_insensitive`, `compare_locale_diacritic_insensitive`,
  `compare_locale_numeric` and `compare_locale_forced_ordering`. Their goldens are the oracle's;
  the reading passes all but the last, which E17 settles. For supplementary
  marks Nashi steps back by whole scalars within the comparison range.
  Check `"z\u{1D165}a"` from UTF-16 offset 1 against `"\u{1D165}b"` in `en_US`.
- X6. `enumerateSubstrings` with `localized` uses `Locale.current` for the boundaries of words
  and sentences; kinds other than the five declared trap.
- X7. `newlines` holds U+000A to U+000D, U+0085, U+2028 and U+2029 (`isNewline` of
  `CFUniChar.c`), `alphanumerics` follows Y5, and `inverted` takes the complement, a
  lone surrogate included. The oracle confirms `newlines` over U+0000 to U+FFFF (Y3).
- X13. Nashi applies E15 left to right to longer byte sequences, taking a single byte
  whenever possible and otherwise a pair. An invalid or incomplete pair fails the conversion.
  To check the EUC rows in mixed text, decode `41 A0 42 A4 22 8E 01 43` with and without
  a trailing unpaired `8E`.

- X14. Swift-foundation's `UnicodeScalar._isGraphemeExtend` uses
  `BuiltInUnicodeScalarSet.graphemeExtends`, corresponding to the set in
  swift-corelibs-foundation's `CFString.c`. Across assigned target scalars the pinned
  bitmap holds Swift's Grapheme_Extend plus emoji modifiers. Nashi uses that union.
  Check a search and replacement of U+1F44B in U+1F44B U+1F3FD with and without
  `literal`, and compare the two with `diacriticInsensitive`.
- X15. E3's `replacing_regex_template` records `value<-key` for reversed groups and
  `a[b]c` for a bracketed whole match. For other templates Nashi follows
  `NSRegularExpression.replacementString` in swift-corelibs-foundation's
  `Sources/Foundation/NSRegularExpression.swift` (swift-6.4.3-RELEASE). The largest
  group number sets the digit count, an absent group contributes nothing and a trailing
  backslash disappears. Check `$02`, `$3` and a final backslash with two groups and
  `$10$01$11` with ten.
- X16. For a difference during a fold, Nashi resumes localized comparison where both
  fold buffers were last empty, as `CFStringCompareWithOptionsAndLocale` in
  `CFString.c` does before X5's backward extension. Check `côté` against `cote` in
  both directions and `fîle2` against `file10` with and without `numeric` in `en_US`.
  The same rule applies to an ASCII difference during an expansion and to
  the first difference after equal numeric runs. Check `zß` against `zst`
  with `caseInsensitive`, and `ß7é` against `ss07è` adding `numeric`, in both
  directions in `en_US`.
- X17. Following the format parser and `__CFStringAppendFormatCore` in
  swift-corelibs-foundation's `Sources/CoreFoundation/CFString.c` at
  swift-6.4.3-RELEASE, Nashi assembles UTF-16 fields before decoding them.
  Precision on `%S` limits the units read up to the first zero, and width counts
  units. A star can name its argument by position. Left alignment cancels the
  zero flag even with a locale. Check `%C%C` with D83D DE00, `[%4.2S]` with
  D83D DE00 0061 0000, `%3$*1$.*2$f` with 7, 2 and 3.5, and `%-05d` with 7 in en_US.
- X18. Nashi applies [range] and [replOcc] to embedded U+0000 like any other
  unit. Check localized search and replacement of `a\0` in `ba\0` both over
  the whole receiver and over just the first two UTF-16 units.
- X19. For byte fields Nashi follows `__CFStringAppendFormatCore` in
  swift-corelibs-foundation's `Sources/CoreFoundation/CFString.c` at
  swift-6.4.3-RELEASE. Each `%c` result is a separate C string ending at the
  first zero, with the bytes widened individually. For `%s` Nashi uses the
  Mac Roman system encoding of that file's Apple branch, after applying the
  byte precision and width. A null pointer gives `(null)`. The public
  `format_characters` and `format_c_string` cover ASCII byte fields only.
  Check `[%3c][%-3c][%C]` with zeroes, `%c%c` with C3 A9 and `[%4.2s]` with
  41 8E 42 00 and with a null pointer.
- X20. The same function replaces the decimal point after formatting a
  floating-point field with the C library. Nashi uses the locale's separator
  even for `%a` and `%A`, keeping the hexadecimal digits and exponent intact.
  `format_float_hex` records `0x1p+0 0X1P-1` for 1 and 0.5 with nil locale.
  Check `[%10.2a][%A]` with 1.25 and -1.5 in de_DE and ar_EG, and `%a` with
  infinity and NaN.

Unspecified: confirm with a probe (target declarations; probes named per item):

- Y1. The raw values of the eight `NSString.EnumerationOptions` constants: Nashi takes those of
  E1; a probe recording `rawValue` of each constant, of `[]`, and of `[.byWords, .reverse]`
  confirms them.
  Oracle answers: `byLines` 0, `byParagraphs` 1, `byComposedCharacterSequences` 2, `byWords` 3,
  `bySentences` 4, `reverse` 256, `substringNotRequired` 512, `localized` 1024
  (`enumerationOptions_raw_values`); `[]` is 0 (`enumerationOptions_raw_empty`);
  `[.byWords, .reverse]` is 259 and `[.localized, .bySentences]` 1028
  (`enumerationOptions_raw_combination`). They are E1's values.
- Y2. The `rawValue` of each of the sixteen `StringTransform` constants: Nashi takes the Core
  Foundation constant names of `CFStringTransform.c` (`")kCFStringTransformToLatin"` and the
  like). A probe recording `StringTransform.<name>.rawValue` for each settles it.
  Probe: `stringTransform_raw_values` records all sixteen constants of [ST], so the domain is
  recorded whole (R68). It does not name `toNumericName`: [ST] (fetched 2026-12-08) does not
  list it.
  Oracle answer: each `rawValue` is the Core Foundation constant name with its leading `)`:
  `")kCFStringTransformFullwidthHalfwidth"`, `")kCFStringTransformHiraganaKatakana"`,
  `")kCFStringTransformLatinArabic"`, `")kCFStringTransformLatinCyrillic"`,
  `")kCFStringTransformLatinGreek"`, `")kCFStringTransformLatinHangul"`,
  `")kCFStringTransformLatinHebrew"`, `")kCFStringTransformLatinHiragana"`,
  `")kCFStringTransformLatinKatakana"`, `")kCFStringTransformLatinThai"`,
  `")kCFStringTransformMandarinLatin"`, `")kCFStringTransformStripCombiningMarks"`,
  `")kCFStringTransformStripDiacritics"`, `")kCFStringTransformToLatin"`,
  `")kCFStringTransformToUnicodeName"` and `")kCFStringTransformToXMLHex"`
  (`stringTransform_raw_values`). They are the names Nashi takes.
- Y3. Which characters `newlines` holds beyond those of X7: a probe recording, for each scalar of
  U+0000 to U+FFFF, whether `"<scalar>".rangeOfCharacter(from: .newlines)` is nil, records the set
  whole (R68).
  Oracle answer: the members of U+0000 to U+FFFF (surrogates left out) are exactly U+000A to
  U+000D, U+0085, U+2028 and U+2029, through `rangeOfCharacter(from:)`
  (`characterSet_newlines_range_of_whole_bmp`) and through `contains`
  (`characterSet_newlines_whole_bmp`); U+10000, U+1F600, U+E0001 and U+10FFFF are not members
  (`characterSet_newlines_astral_sample`). The last two probes call `CharacterSet.contains(_:)`
  (iOS 8.0, https://developer.apple.com/documentation/foundation/characterset/contains(_:),
  fetched 2026-12-08: whether the set holds the scalar), which Nashi declares and api-docs lists.
- Y4. Which ASCII characters each URL set holds beyond the probed ones (E4): a probe recording,
  for each of U+0020 to U+007E, the answer of `addingPercentEncoding(withAllowedCharacters:)` for
  each of the six sets records them whole; whether any set holds a character above U+007F is
  told apart by the same probe over U+0080 to U+00FF and a sample above.
  Probes: `percent_set_ascii_<set>` and `percent_set_high_<set>` for each of the six sets (`urlPathAllowed` holds ';' per `percent_add_path`).
  Oracle answer: for each one-character string of U+0020 to U+007E, the characters left as
  they are (`percent_set_ascii_<set>`) are, for the query, fragment, user, password and host
  sets, exactly those of their masks in `URLComponentAllowedMask`; for the path set, those of its
  mask without `:` (58), which a lone `:` escapes (E4's colon rule; the golden does not say
  whether a `:` after a `/` is escaped). No set leaves a character above U+007F as it is
  (`percent_set_high_<set>`, which record an empty `allowed` for every set).

- Y5. `CharacterSet.alphanumerics.contains(_:)` agrees with the target's `letters` plus
  the number categories Nd, Nl and No for every BMP scalar
  (`characterSet_alphanumerics_whole_bmp`). Of U+105B8 through U+105F8, only U+105B8,
  U+105B9, U+105BB and U+105BC are members. This leaves out all the Todhri letters
  U+105C0 through U+105F3 despite their category Lo, as `letters` does
  (`docs/spec/Foundation/NSString.md`, A38, O-Y). U+10000, U+1D7CE and U+20000 are
  members. U+1F600, U+E0001 and U+10FFFF are absent
  (`characterSet_alphanumerics_astral_sample`).

Not probed (target declarations): `inverted` of a set other than `decimalDigits`; equality and hashing of
`StringTransform` values; `String.EnumerationOptions` values built with `init(rawValue:)` from a
value no constant has. Each would be settled by a probe recording the member's answer over the
inputs just named.

Not probed (alphanumerics): Nashi uses the same rule for the remaining supplementary
scalars. Recording `CharacterSet.alphanumerics.contains(_:)` for every scalar above
U+FFFF outside the Y5 sample would check this.
