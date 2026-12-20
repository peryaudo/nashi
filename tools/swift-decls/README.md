# tools/swift-decls

Reads Swift sources with swift-syntax (the toolchain's own copy, ADR-0019) and says what other
modules can see of them, which bodies are silent stubs, and where the comments are. It is the
reader `tools/lint-integrity` uses for checks 5, 6, 8 and 11, so that no declaration is found by
searching text.

    . harness/env.sh && swift build --product swift-decls && .build/debug/swift-decls <file.swift>...

The files are read as one module: an extension of a type the files declare and do not make public
adds nothing public. A file named twice, a path that is not a regular file (a symbolic link, a
directory, a FIFO), a file that is not UTF-8, or one the parser reports syntax errors in stops the
run with exit status 1 and one line on standard error; a wrong command line exits 2. On success
the answer is one JSON object on standard output, exit status 0.

## Format, version 6

```
{"format": 6, "files": [<file>...]}            one <file> per argument, in the order given
<file>        {"path", "declarations", "stubs", "inheritance", "comments", "unremovedAppleLanguages"}
declaration   {"name", "kind", "line", "enclosing", "graphVisible", "traps", "isClass"}
stub          {"name", "what", "line"}
inheritance   {"type", "inherits", "line"}
comment       {"kind", "line", "endLine", "text"}
unremovedAppleLanguages   [<line>...]
```

Version 6 adds the Boolean `isClass` for declarations written as a class. The first
inherited type of a class can be a superclass or a protocol; readers resolve it against
class declarations before following superclass members.

Version 5 adds the Boolean `traps` to each declaration. It is true when a function, initializer,
subscript or property accessor body consists solely of a direct `nashiUnimplemented` call
(optionally returned). Any such accessor marks its declaration.

Version 4 adds `graphVisible` for the direct-entry rule of check 5 of `tools/lint-integrity`.

- `path` is the argument as given. Lines count from 1.
- A **declaration** is one other modules can see: written `public` or `open`, or written without
  an access level as a member of a `public extension`, as a requirement of a public protocol, or
  as a case of a public enum; every enclosing type is public, and an enclosing extension is not
  written `private`, `fileprivate`, `internal` or `package`. Nothing inside a body of code counts.
  Every clause of an `#if` is read. `kind` is `type`, `typealias`, `associatedtype`, `func`,
  `init`, `subscript`, `var` (also `let`), `case` or `macro`; `line` is that of the declared name.
- `name` is the way `api-docs` names a symbol: the enclosing types, or the extended type as written
  without generic arguments (`Subscribers.Demand`, `Optional`), then the name, with the argument
  labels of a function, initializer, subscript or case with parameters: `S.f(_:x:)`,
  `S.init(from:)`, `S.subscript(_:)` (a subscript parameter has a label only when written with two
  names), `S.==(_:_:)` (an operator's parameters have none), `E.c(_:)`. Backticks are dropped.
  `enclosing` is the part before the last name, empty at file scope.
- `graphVisible` is a Boolean. The Nashi compiler's default symbol graph omits declarations
  with an underscored name (including the names of enclosing types and of function, initializer
  or subscript parameters, except `_` itself), SPI declarations, and declarations marked
  `@available(*, unavailable)`, `@available(iOS, unavailable)` or
  `@available(anyAppleOS, unavailable)`. The flag is false for these declarations and members
  of such types or extensions. The other integrity checks still read all public declarations.
  `UIKitPublicSymbolTests.testTheSymbolGraphOmitsUnderscoredAndUnavailableDeclarations` checks
  the corresponding omissions against the compiler's graph of a local fixture.
- A **stub** is a body of a function, of a subscript's or a property's accessor (or its implicit
  getter), of a visible declaration, that has no statement (`what` is `empty body`) or one
  statement that gives back a literal: `nil`, `true`, `false`, a number with or without `-`, a
  string without interpolation, `[]`, `[:]` (`what` is `returns a literal`), unless a comment
  names where the answer comes from: a decision of a spec memo (`D26`, as a word), a memo path
  `docs/spec/<...>.md`, or a `https://developer.apple.com/` page. Such a comment counts in the body,
  after the declaration on its last line, or before the declaration (or the accessor) with no blank
  line between them; any other comment, and one cut off by a blank line, does not exempt the body.
  Initializers are not read. `name` is that of the declaration, with ` (get)`, ` (set)` and the
  like for an accessor written out.
- An **inheritance** entry is the clause after the colon of every type and extension, visible or
  not: `type` is named as above, `inherits` lists each type as written, without generic arguments
  (one that is not a dotted name, such as `@unchecked Sendable`, as its text).
- A **comment** is one piece of trivia: `kind` is `line` (`//`), `block` (`/* */`), `docLine`
  (`///`) or `docBlock` (`/** */`); `endLine` is the line of its last character; `text` is the
  comment as written. Comments inside string literals are not comments.
- `unremovedAppleLanguages` lists the lines of direct `setVolatileDomain` statements that pass
  a dictionary literal with the key `"AppleLanguages"` or a local dictionary assigned that key
  in the same block. The domain can be `UserDefaults.argumentDomain` (also Foundation-qualified),
  `"NSArgumentDomain"`, or a local constant bound to the domain. A direct restore on the same
  receiver later in the block or in a direct `defer` in that block counts as cleanup when it
  passes a local constant saved from `volatileDomain(forName:)` before the domain changed. Review
  covers state passed through helpers and cleanup that depends on control flow.

The tests are `tools/swift-decls/Tests` (the suite `SwiftDeclsTests`, which `make check` requires)
and the self-test of `tools/lint-integrity`, which reads this format. The first-app report reader
in `tools/api-usage/first-app` is tested against the built executable in
`tools/api-usage/Tests/test_coverage.py`.
