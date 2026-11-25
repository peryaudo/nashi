# Third-party notices

Every dependency is recorded here (PROMPT.md §2.2 item 7). `tools/license-check` cross-checks this
table against `ThirdParty/`, `Package.swift`, and the allowlist.

Columns: name | version | license (SPDX) | kind | origin | purpose.
Kinds: `toolchain` (build tool, not bundled), `system` (found with pkg-config), `vendored`
(`ThirdParty/<name>/`), `vendored-apple-oss` (Apple's official OSS in `ThirdParty/<name>/`, with a
`VERSION` file naming the repository, tag, and commit), `package` (SwiftPM dependency), `test-only`
(not part of the product).

APSL-2.0 code is accepted in `ThirdParty/objc4/` only (PROMPT.md §2.2 item 4): no file outside that
directory carries it, no file inside it carries Nashi's Apache-2.0 SPDX line, and changes to it stay
inside it, where they show as a diff against the release placed there unmodified.

| Name | Version | License | Kind | Origin | Purpose |
|---|---|---|---|---|---|
| swift-toolchain | 6.4.3 | Apache-2.0 | toolchain | https://www.swift.org/install/linux/ | Official Swift compiler, standard library, SwiftPM |
| swift-syntax | as shipped in swift-toolchain 6.4.3 | Apache-2.0 WITH Swift-exception | toolchain | The toolchain's `usr/lib/swift/host` (upstream https://github.com/swiftlang/swift-syntax) | Swift parser for `tools/api-usage`; linked from the toolchain, not vendored, not part of the product (ADR-0019) |
| objc4 | objc4-951.7 | APSL-2.0 | vendored-apple-oss | https://github.com/apple-oss-distributions/objc4 | Objective-C runtime, the source to be ported to ELF and glibc as a shared library of its own (PROMPT.md §6.1); placed unmodified at commit ebfe77e64331034c867285a95d3ac205203291d5, not built yet; its `runtime/llvm-*.h` files come from the LLVM Project under the licenses their headers state (University of Illinois/NCSA, Apache-2.0 WITH LLVM-exception) |
| BIZ-UDGothic | 1.05 | OFL-1.1 | test-only | Ubuntu package fonts-morisawa-bizud-gothic 1.05-2 (upstream https://github.com/googlefonts/morisawa-biz-ud-gothic) | Test fonts (Regular/Bold) in `conformance/fonts/` |
