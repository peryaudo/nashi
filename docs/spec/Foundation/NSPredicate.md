<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSPredicate

Spec memo for `NSPredicate` and its two subclasses `NSComparisonPredicate` and
`NSCompoundPredicate`, for `NSExpression` as far as the predicate format and the two subclasses
need it, and for the six members of the collection classes that filter with a predicate
(`filtered(using:)` / `filter(using:)` of `NSArray`, `NSMutableArray`, `NSSet`, `NSMutableSet`,
`NSOrderedSet`, `NSMutableOrderedSet`). Every statement under "Documented behavior" is an
own-words summary of the cited page; nothing is quoted. Statements marked [CL] come from Apple's
official OSS (swift-corelibs-foundation) and say what that implementation does, which is not
necessarily what iOS does; each such point is also an item under "Unspecified". The first iOS oracle run recorded
successful calls and the process exits described below.

## Sources

Fetched 2026-12-13, one page at a time, at least 1.05 s apart, as the page data the documentation
site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`).

- [P] https://developer.apple.com/documentation/foundation/nspredicate and the pages of its
  members: .../nspredicate/init(format:argumentarray:), .../init(format:arguments:),
  .../init(format:_:), .../init(value:), .../init(block:), .../init(coder:),
  .../withsubstitutionvariables(_:), .../evaluate(with:), .../evaluate(with:substitutionvariables:),
  .../predicateformat, .../allowevaluation(), .../allowevaluation(validator:), .../init(_:),
  .../init(frommetadataquerystring:)
- [CP] https://developer.apple.com/documentation/foundation/nscomparisonpredicate and
  .../init(leftexpression:rightexpression:modifier:type:options:),
  .../init(leftexpression:rightexpression:customselector:), .../init(coder:),
  .../predicateoperatortype, .../comparisonpredicatemodifier, .../leftexpression,
  .../rightexpression, .../customselector, .../options-swift.property; the types .../modifier,
  .../operator, .../options-swift.struct with the page of each constant and of `init(rawValue:)`
- [KP] https://developer.apple.com/documentation/foundation/nscompoundpredicate and
  .../init(type:subpredicates:), .../init(andpredicatewithsubpredicates:),
  .../init(orpredicatewithsubpredicates:), .../init(notpredicatewithsubpredicate:),
  .../init(coder:), .../compoundpredicatetype, .../subpredicates, .../logicaltype with its
  constants and `init(rawValue:)`
- [X] https://developer.apple.com/documentation/foundation/nsexpression (its overview has the
  sections on aggregate, subquery, set and function expressions) and the pages of the 39 members
  listed under "The declarations", among them .../nsexpression/init(forfunction:arguments:) (the
  table of predefined functions) and .../init(forsubquery:usingiteratorvariable:predicate:) (the
  subquery syntax); .../expressiontype-swift.enum with its constants and `init(rawValue:)`
- [F] https://developer.apple.com/documentation/foundation/nsarray/filtered(using:),
  .../nsmutablearray/filter(using:), .../nsset/filtered(using:), .../nsmutableset/filter(using:),
  .../nsorderedset/filtered(using:), .../nsmutableorderedset/filter(using:)
- [G] The Predicate Programming Guide (archived, on developer.apple.com):
  [G-syn] https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Predicates/Articles/pSyntax.html
  (format string syntax), [G-bnf] .../Predicates/Articles/pBNF.html (grammar), [G-cre]
  .../Predicates/Articles/pCreating.html (format strings, code, templates), [G-use]
  .../Predicates/Articles/pUsing.html (evaluation, arrays, null values, regular expressions)
- [CL] Apple's swift-corelibs-foundation at the tag `swift-6.4.3-RELEASE` (the tag of
  `ThirdParty/swift-corelibs-foundation/VERSION`):
  https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/NSPredicate.swift,
  .../Sources/Foundation/NSComparisonPredicate.swift,
  .../Sources/Foundation/NSCompoundPredicate.swift, .../Sources/Foundation/NSExpression.swift

(`...` stands for the longest URL prefix given before it in the same item.) The pinned target is
iOS 26.2; the availability in `api-docs` is what the pages state.

Related memos: `docs/spec/Foundation/KVC.md` (key paths and the collection operators such as
`@count`, `@sum` that a predicate's key path reaches through `value(forKeyPath:)`),
`docs/spec/Foundation/NSRegularExpression.md` (the ICU syntax `MATCHES` uses),
`docs/spec/Foundation/NSArray.md`, `NSSet.md`, `NSOrderedSet.md` (which left the filtering members
to this area).

## Scope

### The declarations

`api-docs/Foundation.json` holds 203 entries of the area; all are declared in
`Sources/Foundation/Predicate/`.

- `NSPredicate` (moved here from `Foundation/TypeIndex`), its nine conformances (`CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`,
  `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`), eleven documented members
  (`init(format:argumentArray:)`, `init(format:arguments:)`, `init(format:_:)`, `init(value:)`,
  `init(block:)`, `init(coder:)`, `withSubstitutionVariables(_:)`, `evaluate(with:)`,
  `evaluate(with:substitutionVariables:)`, `predicateFormat`, `allowEvaluation()`) and the three
  protocol requirements it implements (`copy(with:)`, `encode(with:)`, `supportsSecureCoding`).
- `NSComparisonPredicate` (moved here), its ten conformances (those of `NSPredicate` plus
  `SendableMetatype`), its nine members, and its three nested types: the enumerations
  `Modifier` (3 cases) and `Operator` (14 cases), each with `init?(rawValue: UInt)`, `rawValue` and
  six conformances (`BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable`, `Sendable`,
  `SendableMetatype`), and the option set `Options` (3 constants, `init(rawValue: UInt)`,
  `rawValue`, eight conformances).
- `NSCompoundPredicate` (moved here), its ten conformances, seven members, and the enumeration
  `LogicalType` (3 cases, the same shape as `Modifier`).
- `NSExpression` (moved here), the nine conformances of `NSPredicate`, 36 documented members (both
  `init(forKeyPath:)` overloads, the one taking a `String` and the generic one taking a Swift
  `KeyPath`, and the `init(block:arguments:)` initializer), the three protocol
  requirements, and the enumeration `ExpressionType` (13 cases).
- The six filtering members of [F].

### Left out

- `NSPredicate.init(_:)` (from a Swift `Predicate`, iOS 17) and `NSExpression.init(_:)` (from a
  Swift `Expression`, iOS 18): conversions from the `Predicate` macro types, which belong with
  those types, not with the format. Not declared.
- `NSPredicate.allowEvaluation(validator:)` and the protocol `NSPredicateValidating`: the page
  gives iOS 26.4, above the pinned iOS 26.2. Not declared.
- `NSPredicate.init(fromMetadataQueryString:)`: macOS only. Not declared.
- Spotlight's `ANYKEY` parses and renders; its in-memory evaluation ends the process (see
  "Ended the process").
- The hierarchy of uniform type identifiers (ADR-0211). `UTI-CONFORMS-TO` asks whether one
  type conforms to another, and the answer for two different identifiers is data of the
  UniformTypeIdentifiers framework (the system's declared types and their parents,
  https://developer.apple.com/documentation/uniformtypeidentifiers/system-declared-uniform-type-identifiers),
  not a rule of the predicate format. This area does not carry that table and asks for no
  record of it. `UTI-EQUALS` and `UTI-CONFORMS-TO` are parsed and rendered here; an evaluation
  is in scope only where the goldens answer it (U9). A conformance between two different
  identifiers is left unimplemented (`nashiUnimplemented("NSPredicate.UTI-CONFORMS-TO")`)
  until an area of a UniformTypeIdentifiers module supplies the hierarchy; its probes stay
  failing and are named in `docs/known-gaps.md`. ADR-0223 places that table in Foundation,
  brought by `Foundation/NSItemProvider`; the later item `Foundation/NSPredicateTypeConformance`
  replaces the trap by a lookup in it. Neither is part of this area.
- Core Data's use of predicates (fetch requests, `FETCH`), Cocoa bindings, and the macOS
  predicate editor.

## Documented behavior

### NSPredicate [P], [G-cre], [G-use]

- D1. A predicate is a logical condition, mostly used to filter collections. One is made from a
  format string (parsed by the class), directly from `NSComparisonPredicate`,
  `NSCompoundPredicate` and `NSExpression` objects, or from a template holding variables that are
  later replaced.
- D2. `init(format:argumentArray:)`, `init(format:arguments:)` and `init(format:_:)` put the
  arguments into the format in the order given and parse the result. `init(format:_:)` (iOS 8)
  takes Swift `CVarArg` values; `init(format:arguments:)` takes a `CVaListPointer`;
  `init(format:argumentArray:)` takes an optional array.
- D3. `init(value:)` gives a predicate that always evaluates to the given Boolean.
- D4. `init(block:)` gives a predicate that calls the block with the evaluated object and the
  bindings dictionary and returns what the block returns.
- D5. `evaluate(with:)` tells whether the object meets the predicate's conditions.
  `evaluate(with:substitutionVariables:)` gives the same answer as calling
  `withSubstitutionVariables(_:)` with the bindings and then `evaluate(with:)` on the result; the
  bindings must hold every variable the predicate has.
- D6. `withSubstitutionVariables(_:)` returns a copy with each variable replaced by its value in
  the dictionary; the receiver is unchanged, so one template serves many substitutions. The
  dictionary must hold every variable; to match null one passes `NSNull` (the guide shows the
  result `date == <null>` for `date = $DATE` with `NSNull`).
- D7. `predicateFormat` is a format string of the predicate. It need not equal the string the
  predicate was made from and is not meant as a persistent form; an archive is (the class adopts
  `NSCoding`).
- D8. A predicate decoded with secure coding does not evaluate until `allowEvaluation()` is
  called on it.
- D9. Evaluation works on any object that supports key-value coding for the keys the predicate
  names [G-use].
- D10. Null: a comparison matches null only with null (`nil` or `NSNull`); a dictionary without
  the key does not match `firstName like "Ben"` nor `birthday > <date>`; `firstName = nil` is true
  both for an empty dictionary and for one mapping the key to `NSNull` [G-use].
- D11. In a compound, the second clause is evaluated only when the first does not decide the
  result (the guide's performance advice for `OR` relies on it) [G-use].

### The format string [G-syn], [G-bnf], [G-cre]

- S1. The parser ignores whitespace, treats keywords without regard to case, allows nested
  parentheses, and does no semantic type checking. A `?` is not a token.
- S2. printf-style specifiers are supported. `%@` substitutes an object value (a string, number,
  date...) and a substituted string becomes a quoted string constant; `%K` substitutes a key path
  (no quotes). A specifier or `$variable` inside single or double quotes is not substituted but
  taken literally. `%@` stands for an expression only; using it for a whole predicate raises an
  exception.
- S3. Variables are `$NAME`. An assignment expression `$v := expression` exists in the grammar.
- S4. Comparison operators: `=` and `==`; `>=` and `=>`; `<=` and `=<`; `>`; `<`; `!=` and `<>`;
  `BETWEEN` with a two-element array of lower and upper bound, both inclusive
  (`1 BETWEEN {0, 33}`).
- S5. `TRUEPREDICATE` and `FALSEPREDICATE` always evaluate to true and false.
- S6. Compounds: `AND` / `&&`, `OR` / `||`, `NOT` / `!`.
- S7. String operators: `BEGINSWITH`, `CONTAINS`, `ENDSWITH`, `LIKE` (`?` one character, `*` zero
  or more), `MATCHES` (an ICU regular expression; the guide's examples treat a match as a match of
  the whole string), and the UTI operators. Comparison is case and diacritic sensitive by
  default; `[c]`, `[d]`, `[cd]` after the operator make it insensitive. `[n]` marks normalized
  strings ([CP] `normalized`: it supersedes the other two options and is a performance option).
  The options page says the options apply to `LIKE` and to all the equality and comparison
  operators.
- S8. Aggregates: `ANY`/`SOME`, `ALL`, `NONE` (the same as `NOT (ANY ...)`) before a comparison;
  `IN` (the left side is in the collection on the right; a dictionary's values are used);
  `CONTAINS` and `IN` are aggregate operators or string operators by the types of their operands;
  `array[index]`, `array[FIRST]`, `array[LAST]`, `array[SIZE]`, and for a dictionary
  `dict[key]`.
- S9. Literals: `FALSE`/`NO`, `TRUE`/`YES`, `NULL`/`NIL`, `SELF` (the evaluated object), strings
  in single or double quotes (the two do not end each other: `"a'b'c"` is one string), literal
  arrays `{a, b}`, integers, fixed point, exponent notation, and the prefixes `0x`, `0o`, `0b`.
- S10. Identifiers: C identifiers that are not reserved words; `#word` escapes a reserved word;
  `\ooo` (three octal digits), `\xhh`, `\uhhhh` escapes. The reserved words are those [G-syn] lists
  (`AND`, `OR`, `IN`, `NOT`, `ALL`, `ANY`, `SOME`, `NONE`, `LIKE`, `CASEINSENSITIVE`, `CI`,
  `MATCHES`, `CONTAINS`, `BEGINSWITH`, `ENDSWITH`, `BETWEEN`, `NULL`, `NIL`, `SELF`, `TRUE`, `YES`,
  `FALSE`, `NO`, `FIRST`, `LAST`, `SIZE`, `ANYKEY`, `SUBQUERY`, `FETCH`, `CAST`, `TRUEPREDICATE`,
  `FALSEPREDICATE`, `UTI-CONFORMS-TO`, `UTI-EQUALS`).
- S11. Expressions [G-bnf]: binary `+ - * / **` and unary `-`; key paths `a.b`, `@name`
  (collection operators such as `@count`, `@sum.items.price` [P]); function calls
  `name(args...)` for `sum count min max average median mode stddev sqrt log ln exp floor ceiling
  abs trunc random randomn now`; `FUNCTION(receiver, 'selectorName', args...)`;
  `CAST(value, 'ClassName')`; `SUBQUERY(collection, $x, predicate)` whose result can be used with
  `.@count` or `[size]`; `TERNARY` is not in the guide (the conditional expression of [X] is iOS 9).
- S12. Parse errors raise an exception at run time; the guide's example is `SELF like[c] %@*`.
  `SELF like[c] %@*%@` parses but gives a predicate whose evaluation fails, because each `%@`
  becomes its own quoted string.

### NSComparisonPredicate [CP]

- C1. Made of a left expression, an operator, a right expression, a modifier and options; the
  result is the operator applied to the values of the two expressions.
- C2. `init(leftExpression:rightExpression:modifier:type:options:)` (options default to none);
  `init(leftExpression:rightExpression:customSelector:)`, whose selector takes one argument and
  returns a Boolean, is called on the left value with the right value as argument, and gives the
  operator `.customSelector`.
- C3. `comparisonPredicateModifier` defaults to `.direct`. `.all`: the left side must be a
  collection; false at the first element that does not compare true, else true. `.any`: the left
  side must be a collection; true at the first element that compares true, else false.
- C4. Operators: `lessThan`, `lessThanOrEqualTo`, `greaterThan`, `greaterThanOrEqualTo`,
  `equalTo`, `notEqualTo`, `matches` (full regular expression), `like` (a subset of `matches`, like
  SQL `LIKE`), `beginsWith`, `endsWith`, `in` (for strings: the left is a substring of the right;
  for collections: the left is an element of the right), `customSelector`, `contains` (the left
  side must evaluate to a collection that holds the right), `between` (the right is an array of
  lower and upper bound, inclusive, compared with `compare(_:)` or the class's equivalent).
- C5. `customSelector` is nil when there is none; `leftExpression` and `rightExpression` have the
  pages' "nil if none" note although the Swift type is not optional.

### NSCompoundPredicate [KP]

- K1. An `AND` or `OR` of zero or more predicates, or the `NOT` of one. `AND` of none is true, `OR`
  of none is false; otherwise the result follows the subpredicates.
- K2. `init(type:subpredicates:)`, `init(andPredicateWithSubpredicates:)`,
  `init(orPredicateWithSubpredicates:)`, `init(notPredicateWithSubpredicate:)`; the subpredicate
  array is copied.
- K3. `subpredicates` is typed `[Any]`.

### NSExpression [X]

- X1. Expression kinds: constant value, evaluated object, variable (looked up in the bindings),
  key path (evaluated with `value(forKeyPath:)`), function, union / intersect / minus of sets,
  subquery, aggregate (a collection of expressions), any key, block, conditional (iOS 9).
- X2. Reading a property that does not belong to the receiver's kind raises an exception (the
  pages of `arguments`, `collection`, `constantValue`, `expressionType`, `function`, `keyPath`,
  `left`, `right`, `operand`, `predicate`, `variable`, `true`, `false`).
- X3. Set expressions: the left side must evaluate to an `NSSet`, the right side to any collection
  (array, set or dictionary); they combine like the `NSSet` methods.
- X4. `init(forFunction:arguments:)` takes one of the predefined function names, which are written
  with their colons (`sum:`, `count:`, `min:`, `max:`, `average:`, `median:`, `mode:`, `stddev:`,
  `add:to:`, `from:subtract:`, `multiply:by:`, `divide:by:`, `modulus:by:`, `sqrt:`, `log:`,
  `ln:`, `raise:toPower:`, `exp:`, `ceiling:`, `abs:`, `trunc:`, `random`, `random:`, `now`,
  `floor:`, `uppercase:`, `lowercase:`, `bitwiseAnd:with:`, `bitwiseOr:with:`, `bitwiseXor:with:`,
  `leftshift:by:`, `rightshift:by:`, `onesComplement:`, `noindex:`); the aggregate ones take one
  expression evaluating to an array, the arithmetic ones two expressions, the bitwise ones treat
  numbers as `NSInteger`, `mode:` returns an array, `now` a date. An unknown name raises at once;
  wrong arguments raise at evaluation.
- X5. `init(forFunction:selectorName:arguments:)` calls the named method on the target's value with
  the evaluated arguments; the methods take and return objects; `CAST` converts types.
- X6. `init(forSubquery:usingIteratorVariable:predicate:)` keeps the elements of the collection for
  which the predicate is true, binding each to the variable (which shadows a binding of the same
  name and is restored afterwards).
- X7. `init(block:arguments:)` calls the block with the evaluated object, the argument expressions
  and the context dictionary.
- X8. `expressionValue(with:context:)` evaluates the expression against the object; the context is
  a mutable scratch dictionary valid only during the call.
- X9. `init(expressionType:)` is the designated initializer. `allowEvaluation()` is the
  counterpart of D8.

### Filtering [F], [G-use]

- L1. `NSArray.filtered(using:)` returns the elements for which the predicate is true, in the
  receiver's order. `NSMutableArray.filter(using:)` keeps only those elements in place.
- L2. `NSSet.filtered(using:)` returns the matching elements as a new set (`Set<AnyHashable>` in
  Swift); `NSMutableSet.filter(using:)` removes the others. The page's example keeps `Two` and
  `Three` of `One Two Three Four` for `SELF beginswith 'T'`.
- L3. `NSOrderedSet.filtered(using:)` returns a new ordered set of the matching elements;
  `NSMutableOrderedSet.filter(using:)` keeps only them.

### What Apple's OSS does [CL]

- CL1. swift-corelibs-foundation supports only the value and block predicates: the format
  initializers, `withSubstitutionVariables(_:)`, `allowEvaluation()`, all of
  `NSComparisonPredicate` and all of `NSExpression` are marked unavailable there and stop the
  process if reached. Nothing of the format is answered by it.
- CL2. Its `predicateFormat` is `TRUEPREDICATE` / `FALSEPREDICATE` for value predicates and
  `BLOCKPREDICATE` for block predicates. Its `isEqual` is true for two value predicates of the
  same value and false between distinct block predicates, even a copy.
- CL3. Its `NSCompoundPredicate(type: .not, subpredicates: [])` stops the process; `NOT` evaluates
  only the first subpredicate; `AND` and `OR` fold over the subpredicates.
- CL4. Its enumerations take the raw values of declaration order (`Modifier` 0–2, `Operator`
  `lessThan` 0 … `between` 12 with no `customSelector` case, `LogicalType` `not` 0, `and` 1, `or`
  2, `ExpressionType` 0–12); its `Options` are `caseInsensitive` 1, `diacriticInsensitive` 2,
  `normalized` 4.
- CL5. Its filtering members evaluate each element once in enumeration order; `NSSet`'s result
  converts each element to `AnyHashable`.

## Unspecified: confirm with a probe

Each item names the inputs whose records tell the answers apart. Where a probe would end the
process, the item says so; such a probe records a value before the call and the bounding probes
are the same call with the documented-valid input.

### R. Raw values (domain recorded whole)

- R1. `rawValue` of every case of `Modifier`, `Operator`, `LogicalType` and `ExpressionType`, and
  of the three `Options`: no page gives them, [CL] gives ordinals (CL4) that need not be iOS's.
  The domain is the 33 cases plus 3 options; record each `rawValue`. Also
  `init(rawValue:)` for one value past each enum's largest recorded raw value and for
  `UInt.max` (nil or a case).

### P. The text of `predicateFormat` and `description` (domain recorded whole per construct)

No rule generates the rendering; each construct below is its own datum, recorded as the string.

- P1. Per operator: `a == 1`, `a = 1`, `a != 1`, `a <> 1`, `a < 1`, `a <= 1`, `a =< 1`, `a > 1`,
  `a >= 1`, `a => 1`, `a BETWEEN {1, 2}`, `a IN {1, 2}`, `a CONTAINS 'x'`, `a BEGINSWITH 'x'`,
  `a ENDSWITH 'x'`, `a LIKE 'x*'`, `a MATCHES 'x.*'`, each also with `[c]`, `[d]`, `[cd]`, `[n]`,
  and keywords written in lower case.
- P2. Modifiers: `ANY a.b == 1`, `SOME ...`, `ALL ...`, `NONE ...`.
- P3. Compounds: `a == 1 AND b == 2`, `&&`, `OR`, `||`, `NOT a == 1`, `!(a == 1)`, nested
  `(a == 1 OR b == 2) AND c == 3`, `a == 1 OR b == 2 AND c == 3` (shows the parse tree's grouping
  and so the precedence of `AND` over `OR`); compound predicates built in code with 0, 1, 2 and 3
  subpredicates of each type.
- P4. Constants: `TRUEPREDICATE`, `FALSEPREDICATE`, `init(value:)` both ways, a block predicate.
- P5. Values: strings with `"`, `'`, `\`, newline and non-ASCII; integers, negative numbers,
  `1.5`, `9.2e-5`, `0x1F`, `0o17`, `0b101`; `YES`, `NO`, `TRUE`, `FALSE`, `nil`, `NULL`,
  `NSNull`; an `NSDate` through `%@`; a Swift `Date`; an `NSArray`, `NSSet` and `NSDictionary`
  through `%@`; `SELF`; `$VAR`; `%K` with `a.b`; `#and`.
- P6. Expressions: `a + 1`, `-a`, `a ** 2`, `a * (b + c)`, `@count`, `a.@sum.b`, `a[FIRST]`,
  `a[LAST]`, `a[SIZE]`, `a[2]`, `sum({1, 2})`, `FUNCTION(a, 'uppercaseString')`,
  `CAST('0', 'NSDate')`, `SUBQUERY(a, $x, $x.b == 1).@count > 0`, `TERNARY(a == 1, 'x', 'y')`,
  `$v := 2`.
- P7. `description` and `debugDescription` of a predicate and of an expression: equal to
  `predicateFormat` / to the expression's format, or something else; record for one predicate of
  each of P1–P6 and for `NSExpression(forConstantValue: "x")`, `(forKeyPath: "a.b")`,
  `(forVariable: "v")`, `expressionForEvaluatedObject()`, `(forFunction: "sum:", ...)`.
- P8. `withSubstitutionVariables(["v": "x"])` of `a == $v` and of `a == $v AND b == $w` with
  `["v": 1, "w": NSNull()]`: the resulting `predicateFormat`.

### F. Parsing and arguments

- F1. Which formats parse: the reserved-word spellings of S4–S10 in upper, lower and mixed case;
  `?` outside quotes; `a == 1 AND`; `(a == 1`; `a == 'x`; `%@` standing for a whole predicate;
  `SELF like[c] %@*`; `a ==[x] 'b'` (an unknown option letter); `a ==[dc] 'b'`. A format that
  does not parse is documented to raise, which ends the process (see "Ended the process"): the
  probe records `before` and then calls; the bounding probe is the same format corrected.
- F2. Argument kinds of `init(format:_:)` from Swift: `%@` with `String`, `Int`, `Double`, `Bool`,
  `NSNumber`, `[Int]`, `Date`, `nil` (`NSNull()`); `%d`, `%i`, `%ld`, `%u`, `%f`, `%lf`, `%x`
  with `Int`, `Int32`, `UInt`, `Double`; `%K` with `String`; `%%`; `'%@'` in quotes. Record
  `predicateFormat` and `evaluate(with:)` on a matching object. Fewer arguments than specifiers,
  and more: record the result or that the process ended.
- F3. `init(format:argumentArray:)` with `nil` and with an empty array for a format without
  specifiers; the same predicates through `init(format:_:)` and through `argumentArray`: equal
  `predicateFormat` or not.
- F4. Numbers: the class of the constant (`NSNumber` objCType through
  `(p as! NSComparisonPredicate).rightExpression.constantValue`) for `1`, `1.0`, `1e3`, `0x10`,
  `-1`, `9999999999999999999`.
- F5. Strings: escapes `\n`, `\t`, `\"`, `\'`, `\\`, `\101`, `\x41`, `A` inside quotes, and
  outside quotes in identifiers.
- F6. Parsed structure: for `a == 1`, the class of the result (`NSComparisonPredicate`),
  `leftExpression.expressionType`, `keyPath`, `rightExpression.expressionType`,
  `constantValue`, `predicateOperatorType`, `comparisonPredicateModifier`, `options.rawValue`;
  for `a == 1 AND b == 2 AND c == 3` the number of subpredicates (flattened to 3, or nested 2);
  for `NOT NOT a == 1`; for `TRUEPREDICATE` its class.
- F7. `NSExpression(format:)` for `1 + 2`, `a.b`, `$v`, `SELF`, `{1, 2}`, `sum({1, 2, 3})`,
  `now()`: `expressionType`, `function`, and `expressionValue(with: nil, context: nil)`.

### E. Evaluation

- E1. Numbers: `a == 1` against `a` = `1`, `1.0`, `true`, `"1"`; `a < 2` against `1`, `1.5`,
  `"1"` (string against number: result or ended); `Int` vs `Double` vs `NSDecimalNumber` equality.
  `number_order_nonfinite` and `number_equality_nonfinite` compare boxed NaN and both signed
  infinities against a finite threshold, with finite controls below, at, and above it. The
  oracle records that negative infinity, NaN, and `1.0` satisfy `SELF < 2`, and that
  only `2.0` satisfies `SELF == 2` among the six operands.
  `number_less_nonfinite_pairs`, `number_equal_nonfinite_pairs`, and
  `number_greater_nonfinite_pairs` each record nine Booleans for ordered pairs of boxed
  NaN, negative infinity, and positive infinity. The oracle orders negative infinity below
  NaN, and NaN below positive infinity, in both operand directions. Each of the three values
  compares equal to itself only within this set.
  `number_nan_less_finite` and `number_nan_greater_finite` check both operand directions
  against the most negative finite Double, −1, −0.5, zero, and 1. The oracle orders
  NaN above all three negative operands and below zero and 1.
- E2. Strings: `==`, `<`, `>` between `"a"`, `"B"`, `"b"`, `"é"`, `"e"`, with and without `[c]`,
  `[d]`, `[cd]`; case folding of `"ß"`/`"SS"`, `"İ"`/`"i"`, `"Σ"`/`"ς"`; precomposed `"é"`
  against decomposed `"e\u{301}"` with no option, `[d]` and `[n]`; `[n]` with mixed case.
- E3. `LIKE`: `*` and `?` at start, middle, end, empty pattern, pattern `"*"` against `""`, a
  literal `*` (`\\*` in the pattern), `?` against a character outside the BMP and against a
  composed character sequence.
- E4. `MATCHES`: anchored or not (`"abc" MATCHES "b"`), an invalid pattern `"("` (false or ended),
  `[c]` on `MATCHES`, a number on the left.
- E5. `BEGINSWITH`, `ENDSWITH`, `CONTAINS` with the empty string on either side; `CONTAINS` on an
  array left side holding the right; `IN` with a string right side (substring), an array, a set,
  a dictionary (values, not keys: `"k" IN {"k": "v"}` and `"v" IN ...`).
- E6. `BETWEEN`: the two bounds inclusive; bounds given reversed `{2, 1}`; a non-array right side.
- E7. Modifiers over `[1, 2, 3]` and over `[]`: `ANY a > 2`, `ALL a > 0`, `NONE a > 5`; over a
  non-collection left side; nested `ANY a.b` over an array of dictionaries.
- E8. Null (D10 confirmation and the gaps): `a == nil`, `a != nil`, `a < 5`, `a > 5`,
  `a BEGINSWITH 'x'` against `[:]`, `["a": NSNull()]`, `["a": 1]`; `nil == nil`; `SELF == nil`
  against `NSNull()`.
- E9. Key paths: a missing key in a dictionary (nil); an undefined key on an `NSObject` subclass
  (documented by KVC to raise, so ends the process; bound with a defined key); a Swift struct as
  the evaluated object (bound with a class); `@count`, `@sum`, `@avg`, `@max` on arrays; `a.b` over
  an array of dictionaries.
- E10. Arithmetic: `a + 1 == 3`, `a / 0 == 0` (result or ended), `2 ** 10 == 1024`, `-a == -2`,
  integer vs floating division `7 / 2 == 3.5`.
  The boundary probes all return an NSNumber encoded as `q`:
  - `function_add_int64_overflow` records `Int64.min` for `Int64.max + 1`.
    The `function_add_beyond_double_precision`, `function_subtract_beyond_double_precision`,
    and `function_multiply_beyond_double_precision` probes record exact integer results
    beyond 2^53 as strings.
  - `function_divide_min_neg_two` and `function_divide_min_neg_one` record 4611686018427387904
    and `Int64.min` respectively for division of `Int64.min`.
  - `function_modulus_min_neg_one`, `function_modulus_neg_one`, `function_modulus_zero`,
    and `function_modulus_one` record zero for the remainder of `Int64.min` by −1 and
    of 7 by −1, 0, and 1.
  - `function_leftshift_63`, `function_leftshift_64`, and `function_leftshift_65` record
    `Int64.min`, 3, and 6 for left shifts of 3. `function_rightshift_63`,
    `function_rightshift_64`, and `function_rightshift_65` record 0, 3, and 1 for
    right shifts of 3. These results follow shift counts masked to six bits.
- E11. Compounds: AND of none true, OR of none false (K1 confirmation), NOT of none (constructed
  with `init(type: .not, subpredicates: [])`: result or ended, [CL] ends), NOT of two (which one
  counts), short-circuit counted with block subpredicates (D11: does `false AND block` call the
  block, does `true OR block`).
- E12. Variables: `evaluate(with:)` of `a == $v` without bindings (ended or false);
  `evaluate(with:substitutionVariables: ["v": 1])`; bindings missing `v`; a block predicate's
  second argument under each method (nil, or the dictionary passed).
- E13. `customSelector`: `NSComparisonPredicate(leftExpression: ..., customSelector:
  #selector(NSString.hasPrefix(_:)))` evaluated on strings; its `predicateOperatorType`.
- E14. Dates: `a > %@` with `Date` values on both sides of the bound and equal.
- E15. `NSExpression` evaluation: `expressionValue` of each kind of X1 that has an initializer
  here, with `context: nil` and with an `NSMutableDictionary`; the functions of X4 each with one
  ordinary input (a datum per name: the domain recorded whole), `random`/`now` recorded only by
  class; an unknown function name in `init(forFunction:arguments:)` (documented to raise at once,
  ends the process; bounded by `sum:`); reading `keyPath` of a constant expression (X2: ends).

### C. Identity, copying, coding

- C1. `isEqual` and `hash` between two predicates parsed from the same format, from formats
  differing only in spacing or keyword case, between a parsed and a built `NSComparisonPredicate`,
  between two `init(value: true)`, between two block predicates and a block predicate and its
  copy (CL2).
- C2. `copy()` of each class: the same object or a new one (`===`).
- C3. `supportsSecureCoding` of each class; a keyed archive round trip of `a == 1` (equal after);
  `evaluate(with:)` on a securely decoded predicate before `allowEvaluation()` (D8: false, or
  ended) and after.
- C4. `subpredicates` of a compound made from an `NSMutableArray` mutated afterwards (K2 says
  copied).

### L. Filtering

- L1. Order and count of evaluations: a block predicate recording each object it sees, over an
  `NSArray` of 5, an `NSSet` of 5 (record the count only), an `NSOrderedSet` of 5; for the
  mutable `filter(using:)` the same and the receiver's contents after.
- L2. The element types in the results when the source is a Swift array bridged with `as NSArray`
  (`[Any]` holding `String` / `Int` / `NSNumber`?), and `NSSet.filtered` on a set of `NSNumber`.
- L3. Empty receivers; a predicate that matches all and none; the class of `filtered(using:)`'s
  result for `NSOrderedSet` and `NSMutableOrderedSet` receivers.

### U. Other

- U9. The records cover parsing, rendering and the evaluated identifier pairs below.
  No record of the declared types or further hierarchy pairs is needed here (ADR-0211).

## Answers of the oracle run

Records named below are public goldens under `conformance/goldens/Foundation/NSPredicate/`.

- R1. `raw_modifier` and `raw_logical` record 0, 1, 2. `raw_operator` records 0 through 11,
  then 99 and 100. `raw_expression` records 0 through 7, then 13, 14, 15, 19, and 20, all
  in declaration order. Each accepts the first value after its highest known case and
  `UInt.max`. `raw_options` records 1, 2, and 4, and preserves all bits of `UInt.max`.
  These values take precedence over the ordinals in [CL]. The documented enum shape
  (see “The declarations” and [CP], [KP], [X]) and the observed acceptance of unnamed
  raw values both apply to the four types. The raw-value probes establish the latter.
  A switch over the known cases with an `@unknown default` accommodates unnamed values
  in Swift 6, but that switch syntax alone does not distinguish an imported enum from
  a struct whose static members can be used as expression patterns.
- P1–P4. The `format_*` operator records show symbolic equality and ordering and uppercase
  word operators. `parser_reordered_options` canonicalizes `[dc]` to `[cd]` and
  `parser_unknown_option` omits the unknown flag. `format_quantifiers` uses `ANY` for
  `SOME` and `NOT ANY` for `NONE`. `format_compounds` groups children of another logical
  kind in parentheses. The `compound_and_*`, `compound_or_*` and `compound_not_*` records
  show the empty AND/OR identities, the unadorned single AND/OR child, the prefix for a
  single NOT child and the infix separator when there are multiple NOT children.
  `format_value_initializers` gives `TRUEPREDICATE` and `FALSEPREDICATE`.
- P5–P8. `format_values` quotes strings with double quotes, escapes a double quote
  and a backslash, prints booleans as 0 or 1, and renders literal null as `nil`.
  `format_argument_null` renders an object argument of `NSNull` as `<null>`, while
  `format_substitution` renders a null binding as `nil`.
  `format_argument_array`, `format_argument_set`, and `format_argument_dictionary`
  use braces. `format_argument_date` and `format_argument_swift_date` use an NSDate cast
  with six fractional digits. `format_expressions` records binary arithmetic, subtraction
  from zero for a negated key, indexing, named calls, and subqueries. It also records
  `nil` for casting the string '0' to NSDate. The operator rendering records and
  `expression_descriptions` show the same text for description and debug description.
- F1–F7. `parser_array_optional` equates nil, empty and variadic argument lists when there
  are no placeholders. `parser_excess_arguments` shows surplus arguments are ignored.
  `parser_percent_escape` renders a standalone escaped percent as a string value.
  `parser_quoted_placeholders` records their literal spelling. The `variadic_*` and
  `parser_va_list` records cover object, key path, signed, unsigned and floating
  substitutions. `parser_number_representation` records i for small nonnegative decimal
  and hex integers, q for the negative integer, Q for the large unsigned integer, and d for
  fractional and exponent syntax. Unlike S9, `format_values` renders the binary and octal
  prefix examples as 0. `parser_string_escapes` decodes the named and numeric escapes in
  quoted strings. `parser_comparison_structure` exposes a comparison with key path and
  constant children, `parser_compound_structure` flattens a chain of three AND clauses,
  `parser_double_negation` yields a comparison with neither NOT wrapper, and
  `parser_true_structure` yields the same concrete class as the value initializer,
  distinct from the base class and both public subclasses. The `expression_format_*` records
  distinguish function, path, variable, aggregate and evaluated-object expressions.
- E1–E6. `number_equality` equates the numeric, Boolean and decimal forms of one and
  distinguishes the string. `string_equal_default` distinguishes even canonically equivalent
  strings. The `string_equal_*`, `string_greater_*`, and `string_less_*` records distinguish
  folding from literal ordering. `like` records that an empty pattern misses an empty target,
  a star matches it, and a question mark matches an emoji and a composed sequence.
  `matches` requires a full string match and `matches_case` records case folding.
  `begins`, `ends`, `contains`, `contains_array`, and the `in_*` records distinguish
  empty strings, substring and collection membership, with dictionary membership by value.
  `between_bounds` includes endpoints and `between_reversed` includes both endpoints and
  the interior even with reversed bounds.
- E7–E12. `quantifier_all` and `quantifier_any` record the empty collection identities,
  and `quantifier_nested` projects a key path across the elements. `null_key_2` distinguishes
  both forms of null from nonnull ordered values. `kvc_object_defined` covers object KVC
  and `evaluate_key_count` covers the count operator. `evaluate_division` distinguishes
  integer division from floating division, and `evaluate_zero_division` matches zero
  for the recorded integer division by zero. The compound short-circuit records show
  that the later block is not entered. `variables_block` records nil bindings for plain
  evaluation and the supplied bindings for explicit evaluation. The independent,
  null-equivalence, and constructed-compound binding records check replacement across
  independent copies and compare replacement to direct evaluation.
  `variables_substituted_block` records that plain evaluation of the bound block
  sees no saved limit, explicit evaluation sees the supplied limit, and plain
  evaluation of the original template still sees no limit.
  `variables_substituted_block_keys` supplies two distinct keys and records a single
  block call with a nil bindings dictionary on plain evaluation.
- E13–E15. `comparison_custom_selector` exposes the selector and applies its Boolean
  result. `selector_name_explicit_operator` records the custom operator and the
  supplied `hasPrefix:` selector. For parsed and directly constructed built-in comparisons,
  `selector_names_parsed` and `selector_names_constructed` record `compare:` for ordering
  and BETWEEN, `isEqual:` for equality and inequality, `matches:` and `like:` for their
  corresponding operators, `rangeOfString:options:` for BEGINSWITH and ENDSWITH, and
  `containsObject:` for IN and CONTAINS. The returned selectors differ from the nil
  behavior described in C5. `evaluate_date` orders dates. The `expression_kind_*`, `expression_set_*`,
  `expression_conditional_false`, and `expression_block_alias` records cover construction
  and evaluation. `expression_kind_subquery` preserves the outer binding. The
  `function_*` records give one result per predefined function, including the
  `randomn:` name in `function_random_bound` and the return classes for time and randomness.
  `expression_object_selector_arguments` records object arguments in source order at
  arities zero through three. `expression_string_selector_availability` records that
  an NSString receiver reports support for `hasPrefix:`, `hasSuffix:`,
  `uppercaseString`, and `lowercaseString` through `responds(to:)`.
  `expression_object_selector_nil` records nil for the empty
  argument and a nonnil result from the same selector for the nonempty argument.
  `expression_object_selector_four_arguments` records successful evaluation, the
  returned object, and all four distinct object arguments in source order.
- C1–C4. The `equality_*` records equate equivalent parsed and constructed comparisons,
  and distinguish blocks, including a block and its copy. The `copy_*` records show
  that a value predicate copies as itself and that comparison, compound, and expression
  copies are equal and distinct. `copy_predicate`, `copy_comparison`, `copy_compound`,
  and `copy_expression` record `supportsSecureCoding == true` on their respective classes.
  The `archive_*` records show successful keyed decoding and evaluation after allowing
  it. `compound_subpredicate_snapshot` shows the
  initializer preserves the original children when the source array is later changed.
- L1–L3. The `filter_*` records cover order, multiplicity, empty receivers, immutable
  results, and in-place mutation. `filter_array_bridged_types` records Swift strings and
  bridgeable numbers. `filter_set_bridged_types` records number objects in the
  `AnyHashable` bases. The bound-template records cover all three collection families.
- U9. `parser_anykey` records parsing and rendering only. `parser_uti_equals` records the
  rendering of `UTI-EQUALS` and true for two identical identifiers (`public.png`).
  `parser_uti_conforms` records the rendering of `UTI-CONFORMS-TO` and true for `public.png`
  against `public.image`. `evaluate_uti_equality_identifiers` records true for `public.png`
  against `PUBLIC.PNG` and false against `public.image` and the undeclared identifier.
  `evaluate_uti_conformance_direction` records true for the undeclared identifier against
  itself and for `public.png` against `PUBLIC.IMAGE`. Conformance between different
  identifiers stays unimplemented here (ADR-0211).

The public compile goldens require `SendableMetatype` on both predicate subclasses and
record the `NSExpression.init(block:arguments:)` initializer
(`compile_conforms_NSComparisonPredicate_SendableMetatype`,
`compile_conforms_NSCompoundPredicate_SendableMetatype`, and `compile_expression_init_block`).

## Ended the process

- Pass a nonempty collection to `average:`, `min:`, `max:`, `median:`,
  `stddev:`, and `mode:`. The iOS oracle terminated when
  `NSExpression.expressionValue(with:context:)` evaluated each predefined
  function with an empty constant array as its sole argument, nil object,
  and nil context. `average:`, `stddev:`, and `mode:` raised
  `NSInvalidArgumentException` for the collection argument. `min:` and
  `max:` raised the same exception for the empty collection. `median:`
  raised `NSRangeException` for an out-of-bounds array index. The repaired
  probes record construction, and separate singleton probes exercise the
  nearest nonempty input.

- Evaluate CAST to NSDecimalNumber only for inputs accepted by the conversion.
  Boxed Double NaN and positive infinity are outside that domain. For each,
  the iOS oracle terminated with an unsupported conversion exception from
  `NSExpression.expressionValue(with:context:)` on
  `CAST(value, 'NSDecimalNumber')`, with the boxed number under `value` in
  the input dictionary and nil context. The repaired probes
  `evaluate_cast_decimal_nan` and `evaluate_cast_decimal_positive_infinity`
  stop before evaluation. The fractional and negative-infinity probes
  evaluate the same expression with accepted Double inputs.

- Evaluate a numeric array index only when it is in the array's bounds.
  The iOS oracle process ended with an array-index-out-of-range diagnostic when
  `NSExpression.expressionValue(with:context:)` evaluated `a[%@]` with a boxed
  `-1`, or `a[1]`, against a dictionary whose `a` was the singleton array
  `[7]`. The repaired probes stop after constructing the expressions. The
  adjacent valid inputs are covered by singleton index zero and index one in
  a two-element array.

- Use a numeric index that converts to a position within the array.
  The iOS oracle process ended with an array-index-out-of-range diagnostic
  when an `NSExpression` created with `a[%@]` evaluated with
  `expressionValue(with:context:)` against `["a": [7]]` and a nil context,
  with either boxed positive infinity or boxed `UInt64.max`. The repaired
  probes stop after constructing the expressions. The adjacent valid
  position is zero, also probed with boxed Double and UInt64 inputs.

- Evaluate CAST only when the target class exists and the conversion is
  supported for the input value. With `["value": 42]` and a nil context,
  `NSExpression.expressionValue(with:context:)` on
  `CAST(value, 'NSNull')` ended with an unsupported conversion exception.
  The same call on `CAST(value, 'NashiPredicateProbeUnknownCastTarget')`
  ended with a missing class exception. The repaired probes stop after
  constructing the expressions. The NSString probe evaluates the same
  numeric input with a supported target.

The first iOS oracle run ended the process for the public calls below. Each name identifies the
probe that now stops before the failing call or uses a nearby input. The inputs listed here are
from the crashing run. Recorder conversion errors are probe errors.

- A CAST to NSNumber requires a value the conversion accepts. The iOS
  oracle terminated during `NSExpression.expressionValue(with:context:)`
  for `CAST(value, 'NSNumber')` with `["value": "invalid"]` and nil context.
  `evaluate_cast_invalid_nsnumber` now records the expression before the
  failing call. `evaluate_cast_nsnumber` evaluates a valid numeric string.
- Array indexing requires a numeric index or a recognized symbolic index.
  The iOS oracle terminated during `NSExpression.expressionValue(with:context:)`
  for `a[%@]` with either the string `"0"` or an `NSNull` argument, against
  `["a": [7]]` and nil context. The repaired probes record the format.
  `evaluate_index_double_zero` evaluates boxed numeric zero on the same
  array, and `evaluate_index_singleton_first` evaluates the symbolic `FIRST`.

- Decoded predicates need evaluation enabled before evaluating.
  - `archive_before_allow` used `let original = NSPredicate(format: "a == 1")`, `let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)`, `guard let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSPredicate.self, from: data) else {`, `r.record("matches", decoded.evaluate(with: ["a": 1]))`.

- BETWEEN requires an array of bounds. ANY and ALL require an array or set as the left operand.
  - `between_scalar` used `let predicate = NSPredicate(format: "SELF BETWEEN 2")`, `let objects: [Any?] = [1]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `quantifier_scalar` used `let predicate = NSPredicate(format: "ANY a > 2")`, `let objects: [Any?] = [["a": 3]]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.

- Use the selector-taking initializer to construct an `NSComparisonPredicate` with a
  custom operator. The oracle ended the process with “Unknown predicate type 11” while
  constructing a new comparison through `init(leftExpression:rightExpression:modifier:type:options:)`
  with an evaluated-object expression on the left, the constant `"x"` on the right,
  modifier `.direct`, type `.customSelector`, and empty options.
  `selector_name_explicit_operator` keeps those operands and supplies `hasPrefix:` through
  the selector-taking initializer. `selector_names_constructed` covers built-in operator
  types with the same operands through the operator-taking initializer.

- Construct a NOT compound with a child predicate.
  - `compound_not_0` used `let children: [NSPredicate] = []`, `let predicate = NSCompoundPredicate(type: .not, subpredicates: children)`, `r.record("matches", predicate.evaluate(with: nil))`.

- Use supported aggregate function syntax when evaluating a predicate on an array. These SELF key paths reached undefined keys.
  - `evaluate_average` used `let predicate = NSPredicate(format: "SELF.@avg.self == 2")`, `let objects: [Any?] = [[1, 3], [9]]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `evaluate_maximum` used `let predicate = NSPredicate(format: "SELF.@max.self == 3")`, `let objects: [Any?] = [[1, 3], [9]]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `evaluate_sum` used `let predicate = NSPredicate(format: "SELF.@sum.self == 3")`, `let objects: [Any?] = [[1, 2], [9], [Int]()]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.

- Bind the referenced variable in the evaluation context or predicate substitutions before evaluating.
  - `expression_format_variable` used `let expression = NSExpression(format: "$v")`, `let value = expression.expressionValue(with: nil, context: nil)`.
  - `expression_unbound_variable` used `let expression = NSExpression(forVariable: "item")`, `r.record("value", expression.expressionValue(with: nil, context: nil))`.
  - `variables_implicit` used `let predicate = NSPredicate(format: "a == $v")`, `let objects: [Any?] = [["a": 1]]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `variables_missing` used `let predicate = NSPredicate(format: "a == $v")`, `r.record("matches", predicate.evaluate(with: ["a": 1], substitutionVariables: [:]))`.
  - `variables_nil` used `let predicate = NSPredicate(format: "a == $v")`, `r.record("matches", predicate.evaluate(with: ["a": 1], substitutionVariables: nil))`.

- Use a supported function name and arity when constructing an expression.
  - `expression_unknown_function` used `let expression = NSExpression(forFunction: "nashiUnknownFunction:", arguments: [NSExpression(forConstantValue: [1, 2])])`.
  - `function_random_bound` used `let expression = NSExpression(forFunction: "random:", arguments: [NSExpression(forConstantValue: 8)])`, `let value = expression.expressionValue(with: nil, context: nil)`.

- Read an accessor appropriate to the expression kind.
  - `expression_wrong_kind` used `let expression = NSExpression(forConstantValue: "sample")`, `r.record("keyPath", expression.keyPath)`.

- Evaluate key paths on receivers that expose the named key through KVC.
  - `kvc_object_undefined` used `let object = PredicateKVCAbsentObject()`, `let predicate = NSPredicate(format: "absent == 7")`, `r.record("matches", predicate.evaluate(with: object))`.
  - `kvc_struct` used `let number: Int`, `let predicate = NSPredicate(format: "number == 7")`, `r.record("matches", predicate.evaluate(with: Value(number: 7)))`.

- Use a valid regular expression with string operands. Use strings for substring operations and compatible types for ordering.
  - `matches_invalid` used `let predicate = NSPredicate(format: "SELF MATCHES '('")`, `let objects: [Any?] = ["abc"]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `matches_number` used `let predicate = NSPredicate(format: "SELF MATCHES '1'")`, `let objects: [Any?] = [1]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `null_key_4` used `let predicate = NSPredicate(format: "a BEGINSWITH 'x'")`, `let objects: [Any?] = [[:] as [String: Any], ["a": NSNull()], ["a": 1]]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.
  - `number_order_string` used `let predicate = NSPredicate(format: "a < 2")`, `let objects: [Any?] = [["a": "1"]]`, `r.record("matches", objects.map { predicate.evaluate(with: $0) })`.

- Reserve in-memory evaluation for predicates without Spotlight-only ANYKEY.
  - `parser_anykey` used `let predicate = NSPredicate(format: "ANYKEY == 'leaf'")`, `r.record("matches", predicate.evaluate(with: ["name": "leaf"]))`.

- Supply a complete predicate grammar, valid identifiers and operators, and enough arguments for placeholders in expression positions.
  - `format_between` used `format = "a BETWEEN[c] {1, 2}"`, `let predicate = NSPredicate(format: format)`.
  - `parser_identifier_hex` used `"\\x61 == 1"` with `NSPredicate(format:)`.
  - `parser_identifier_octal` used `"\\141 == 1"` with `NSPredicate(format:)`.
  - `parser_identifier_unicode` used `"\\u0061 == 1"` with `NSPredicate(format:)`.
  - `parser_missing_arguments` used `let predicate = NSPredicate(format: "SELF == %@", argumentArray: [])`.
  - `parser_open_paren` used `let predicate = NSPredicate(format: "(a == 1")`.
  - `parser_open_quote` used `let predicate = NSPredicate(format: "a == 'x")`.
  - `parser_question` used `let predicate = NSPredicate(format: "a == ?")`.
  - `parser_unfinished_and` used `let predicate = NSPredicate(format: "a == 1 AND")`.
  - `parser_unquoted_star` used `let predicate = NSPredicate(format: "SELF like[c] %@*", argumentArray: ["a"])`.
  - `parser_whole_placeholder` used `let predicate = NSPredicate(format: "%@", argumentArray: [NSPredicate(value: true)])`.

## Additional oracle results for arithmetic and indexing

- E10. `function_subtract_int64_underflow` records `Int64.max` for
  `Int64.min - 1` and `function_multiply_int64_overflow` records −2 for
  `Int64.max * 2`, both encoded as `q`. With `UInt64.max` and signed 1
  as operands, `function_add_uint64_signed` records 0 with encoding `q`,
  and `function_subtract_uint64_signed` records `UInt64.max - 1` with
  encoding `Q`. `function_multiply_uint64_signed` and
  `function_divide_uint64_signed` both record `UInt64.max` with encoding
  `Q`. `function_divide_uint64_negative` records 1 with encoding `q` for
  boxed `UInt64.max` divided by boxed `Int64(-2)`, consistent with unsigned
  division after converting the signed operand to its unsigned bit pattern.
  `function_leftshift_negative` and `function_rightshift_negative`
  record `Int64.min` and 0 respectively for shifts of 3 by −1, both
  encoded as `q`.
- S8. `evaluate_index_fractional` and `evaluate_index_nan` return 7 for
  boxed indices 0.5 and NaN on `[7]`. `evaluate_index_double_zero` and
  `evaluate_index_unsigned_zero` return 7 for boxed zero of those types.
  `evaluate_index_empty_first` and `evaluate_index_empty_last` return nil
  on an empty array. The construction-only goldens
  `evaluate_index_positive_infinity` and `evaluate_index_uint64_max`
  record `a[inf]` and `a[18446744073709551615]` respectively. The original
  evaluation outcomes are recorded under “Ended the process”.

## CAST oracle observations

- `evaluate_cast_decimal_uint64_max`, `evaluate_cast_decimal_fraction`, and
  `evaluate_cast_decimal_negative_infinity` record NSDecimalNumber results
  with string values `"18446744073709551615"`, `"0.1"`, and `"0"` for boxed
  `UInt64.max`, Double `0.1`, and negative infinity, respectively.
  The NaN and positive-infinity probes record the function expression
  before evaluation. The evaluation outcomes are under “Ended the process”.
- `evaluate_cast_decimal_to_number` constructs its input with
  `NSDecimalNumber(string:)` and records that CAST to NSNumber returns
  the original NSDecimalNumber object with string value
  `"0.1234567890123456789"`.
- `expression_cast_literal_number` and `expression_cast_literal_decimal`
  record constant expressions with description `"42"` for integer literal
  CASTs to NSNumber and NSDecimalNumber.

- `format_expressions` records `nil` for a constant string cast to NSDate.
  With a key path as the source, `evaluate_cast_nsstring` records the string
  `"42"` from numeric 42, `evaluate_cast_nsnumber` records an NSNumber
  encoded as `d` with string value `"42.5"` from that numeric string,
  and `evaluate_cast_nsdate` records a date 42.5 seconds after the
  Foundation reference date from numeric 42.5.
- `evaluate_cast_nsnull` and `evaluate_cast_unknown_class` record both
  operands in the constructed CAST expression. Evaluation ended in the
  earlier oracle runs cited under “Ended the process”. The target traps
  on evaluation for conversions outside the supported type pairs.
- `evaluate_cast_constant_nsstring` records a quoted string in the format
  and the string value `"42"` on evaluation of a numeric literal cast to
  NSString. For a numeric key-path value, `evaluate_cast_numeric_nsnumber`
  records `"42"` with encoding `q`, and `evaluate_cast_nsdecimalnumber`
  records an NSDecimalNumber with string value `"42"` and encoding `d`.
- `evaluate_cast_invalid_nsnumber` records the CAST format before evaluation.
  `evaluate_index_numeric_string` and `evaluate_index_null` record
  `a["0"]` and `a[<null>]` before evaluation.
  `evaluate_index_singleton_first` records the selected element of `[7]`.

## Empty aggregate inputs

- `function_sum_empty` and `function_sum_format_empty` record a boxed zero
  with encoding `q` for `sum:` with an empty constant array and `sum(SELF)`
  evaluated on an empty array, respectively. The other six aggregate calls
  terminated on evaluation as described under “Ended the process”.
- For a singleton integer array, `function_min_singleton`,
  `function_max_singleton`, and `function_median_singleton` record the
  element's value with encoding `q`. `function_average_singleton` records
  the same value with encoding `d`, and `function_stddev_singleton` records
  zero with encoding `d`. `function_mode_singleton` records a one-element
  array containing the input's numeric value as a string.

## Not probed

- The block format probe was discarded after three disagreeing oracle runs.
  [CL] supplies the block format spelling used here.
- The repaired inputs record valid calls, while the original process-ending inputs remain
  documented above. The negative compile results for plain `Sendable` on the two predicate
  subclasses and for the `forBlock:` spelling still need compile-failure measurements.
- `NSCoding` records establish round-trip behavior and the evaluation gate. Interoperability
  would require recording the archive keys and allowed classes for each expression kind and
  predicate class, including nested classes and absent bindings.
- For custom Swift subclasses, record copy and substitution identity and whether overriding
  `evaluate(with:)` changes compound evaluation.

Other points under "Unspecified" remain open wherever the named inputs do not have records.
