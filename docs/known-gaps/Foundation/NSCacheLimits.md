<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits: known gaps

`NSCache.evictsObjectsWithDiscardedContent` traps with its name. `NSDiscardableContent` is not
declared, so a cache tells no object to discard its content. The cache does not respond to
memory pressure.

Open, not verified against the oracle: the probes of the area have no goldens yet, and have not
been built. The rules they are to decide are listed under "Unspecified" in
`docs/spec/Foundation/NSCacheLimits.md`.
