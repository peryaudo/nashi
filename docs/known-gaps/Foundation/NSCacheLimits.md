<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits: known gaps

`NSCache.evictsObjectsWithDiscardedContent` traps with its name. `NSDiscardableContent` is not
declared, so a cache tells no object to discard its content. The cache does not respond to
memory pressure.

Open, not verified against the oracle: `limit_and_cost_extremes` has no golden yet. No public
probe with a golden is left failing. The rules no probe records are listed under "Not probed" in
`docs/spec/Foundation/NSCacheLimits.md`.
