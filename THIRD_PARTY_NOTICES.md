# Third-party notices

Every dependency is recorded here (PROMPT.md §2.2 item 7). `tools/license-check` cross-checks this
table against `ThirdParty/`, `Package.swift`, and the allowlist.

Columns: name | version | license (SPDX) | kind | origin | purpose.
Kinds: `toolchain` (build tool, not bundled), `system` (found with pkg-config), `vendored`
(`ThirdParty/<name>/`), `package` (SwiftPM dependency), `test-only` (not part of the product).

| Name | Version | License | Kind | Origin | Purpose |
|---|---|---|---|---|---|
| swift-toolchain | 6.4.3 | Apache-2.0 | toolchain | https://www.swift.org/install/linux/ | Official Swift compiler, standard library, SwiftPM |
| swift-syntax | as shipped in swift-toolchain 6.4.3 | Apache-2.0 WITH Swift-exception | toolchain | The toolchain's `usr/lib/swift/host` (upstream https://github.com/swiftlang/swift-syntax) | Swift parser for `tools/api-usage`; linked from the toolchain, not vendored, not part of the product (ADR-0019) |
| BIZ-UDGothic | 1.05 | OFL-1.1 | test-only | Ubuntu package fonts-morisawa-bizud-gothic 1.05-2 (upstream https://github.com/googlefonts/morisawa-biz-ud-gothic) | Test fonts (Regular/Bold) in `conformance/fonts/` |
