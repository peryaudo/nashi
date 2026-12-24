<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits: known gaps

`NSCache.evictsObjectsWithDiscardedContent` traps with its name. `NSDiscardableContent` is not
declared, so a cache tells no object to discard its content. The cache does not respond to
memory pressure.

The rules no probe records are listed under "Not probed" in
`docs/spec/Foundation/NSCacheLimits.md`.

- Review finding open, not verified against the oracle: `Sources/Foundation/Cache/NSCache.m`:99: Whether a subclass's override of `removeAllObjects()` is called when the cache is released, and whether an override of `setObject(_:forKey:cost:)` is called by `setObject(_:forKey:)`; the target calls both.
