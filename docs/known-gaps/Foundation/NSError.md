<!-- SPDX-License-Identifier: Apache-2.0 -->
# Outstanding inventory finding: Foundation/NSError

`compile_ownership_constant_NSUserCancelledError` is a public target-area probe.
Its current oracle golden records `compiles = true` for an `Int` reference to
`Foundation.NSUserCancelledError`. The filtered Linux target judge reported
`0/1 PASS` with a build error because the declaration is missing.

The constant is not an entry in `api-docs/Foundation.json`. Its numeric value is
not in either of the compile goldens. The declaration waits for the official API
inventory entry and a value observation of the global constant. This is an
inventory and probe finding, not a missing-module known gap. See
`docs/spec/Foundation/NSError.md`, First app inventory follow-up.
