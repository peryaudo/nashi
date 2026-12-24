<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits: known gaps

`NSCache.evictsObjectsWithDiscardedContent` traps with its name. `NSDiscardableContent` is not
declared, so a cache tells no object to discard its content. The cache does not respond to
memory pressure.

Open, not verified against the oracle: `compile_members`, `delegate_during_eviction` and
`delegate_during_removal` have no golden yet. Reading the cache from inside
`cache(_:willEvictObject:)` ended the simulator's process ("Ended the process" in
`docs/spec/Foundation/NSCacheLimits.md`), so no probe records what it answers.
