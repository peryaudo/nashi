<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits: known gaps

`NSCache.evictsObjectsWithDiscardedContent` traps with its name. `NSDiscardableContent` is not
declared, so a cache tells no object to discard its content. The cache does not respond to
memory pressure.

The rules no golden records yet are listed under "Unspecified" in
`docs/spec/Foundation/NSCacheLimits.md`.
