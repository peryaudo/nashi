<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits

Spec memo for the class `NSCache` and the protocol `NSCacheDelegate`. Every statement under
"Documented behavior" is an own-words summary of the cited page. `[G:name]` is the golden of
that public probe.

## Sources

Fetched 2026-12-23 from developer.apple.com as the page data the documentation site renders.
`C` = `https://developer.apple.com/documentation/foundation/nscache`,
`D` = `https://developer.apple.com/documentation/foundation/nscachedelegate`.

| Tag | Page |
|---|---|
| [C] | C |
| [Cname] | C/name |
| [Ccount] | C/countlimit |
| [Ccost] | C/totalcostlimit |
| [Cset] | C/setobject(_:forkey:cost:) |
| [Crm] | C/removeobject(forkey:) |
| [Cdel] | C/delegate |
| [Cdis] | C/evictsobjectswithdiscardedcontent |
| [D] | D, D/cache(_:willevictobject:) |

Apple's open source: swift-corelibs-foundation, `Sources/Foundation/NSCache.swift` (Apache-2.0
with the runtime library exception), read and not copied.

## Documented behavior

1. The cache holds values by keys and may evict them; it may be used from several threads; it
   does not copy its keys [C].
2. `name` is the empty string until set [Cname].
3. `countLimit` and `totalCostLimit` are 0 until set, and 0 is no limit. Neither is strict: an
   object over a limit may go at once, later or never [Ccount, Ccost]. The order of eviction is
   not guaranteed [Ccost, Cset].
4. `setObject(_:forKey:cost:)` adds the cost to the total the limit is compared with; 0 is the
   cost to pass when there is none to give [Cset].
5. `removeObject(forKey:)` removes the value of a key [Crm].
6. The delegate is held `unowned(unsafe)` [Cdel]. It hears `cache(_:willEvictObject:)`, an
   optional method, of an object about to be evicted or removed, and must not modify the cache
   there [D].
7. `evictsObjectsWithDiscardedContent` is true by default, and a removed `NSDiscardableContent`
   object is told to discard its content [C, Cdis].

## Unspecified

What the pages leave open, as the simulator answered it. The open source differs (it orders
entries by cost, holds its delegate weakly and does not tell the delegate of removals) and
describes another platform's implementation.

- U1. A limit passed by `setObject` evicts at once, the least recently used object first, until
  the limits hold [G:count_limit_two, G:count_limit_one, G:cost_limit_order, G:both_limits]. A
  total equal to the limit is kept. An object whose cost alone passes the limit is evicted at
  once, after every other object [G:cost_over_limit]. Objects set without a cost add nothing to
  the total [G:both_limits].
- U2. `countLimit = -1` reads back 4294967295 and `totalCostLimit = -1` reads back -1; three
  objects stay under either [G:negative_limits]. An object set with cost -5 under a limit of 10
  is evicted at once; later costs of 8, 6 and 4 are counted as if it had never been there
  [G:negative_cost].
- U3. Lowering a limit below the contents evicts at the assignment [G:limit_lowered].
- U4. Reading an object makes it the most recently used. Setting a key again with another
  object tells the delegate of the old value, and the key counts as newly used
  [G:count_limit_order].
- U5. The delegate hears of evictions, of `removeObject(forKey:)` of a present key (not of an
  absent one), of each object at `removeAllObjects()`, of a value replaced by a different object
  (not by the same one) and of each object when the cache is released [G:delegate_removals,
  G:delegate_replacement, G:delegate_cache_released].
- U6. During the call, for an eviction by a limit and for `removeObject(forKey:)`, the `cache`
  argument is the same cache and its `name` can be read [G:delegate_during_eviction,
  G:delegate_during_removal].
- U7. A mutable key is not copied: after it changes, neither the old text, the new text nor the
  key itself finds the value. An equal but distinct key replaces the value of the first
  [G:mutable_and_equal_keys].
- A new cache has an empty name, limits of 0 and no delegate [G:defaults_and_name]. `NSCache`
  is not `Sendable` [G:compile_sendable].

## Ended the process

The oracle run of 2026-12-23 ended the process in `delegate_during_eviction` (a count limit of
1 passed by a second `setObject`) and in `delegate_during_removal` (`removeObject(forKey:)` of a
present key). In both, the delegate called `object(forKey:)` on the same `NSCache<NSString,
Item>`, with the key of the object it was being told of, from inside
`cache(_:willEvictObject:)`. The result gives no diagnostic, so that this read is the cause is an
inference. The two probes now stop one step short, without the read, and their goldens show
that reading `name` there returns.

Precondition: during `cache(_:willEvictObject:)` the calling thread neither reads an object of
that cache nor changes what it holds (`object(forKey:)`, the two `setObject`,
`removeObject(forKey:)`, `removeAllObjects()`, and the setters of the two limits). The read is
the observation; the changes are what [D] says is not possible there. The target ends the
process on any of these. Other members and other caches may be used.

## Probes

The public probes of `conformance/probes/Foundation/NSCacheLimits/`:

| Behavior | Probes |
|---|---|
| Declarations | `compile_members`, `compile_delegate` |
| Whether `NSCache` is `Sendable` (the class page does not say) | `compile_sendable` |
| Defaults and `name` | `defaults_and_name` |
| `countLimit`, reading and setting again (U1, U4) | `count_limit_two`, `count_limit_order`, `count_limit_one` |
| `totalCostLimit` (U1) | `cost_limit_order`, `cost_over_limit`, `both_limits` |
| Negative limits and costs (U2) | `negative_limits`, `negative_cost` |
| Lowered limits (U3) | `limit_lowered` |
| Delegate on removal, replacement and release (U5) | `delegate_removals`, `delegate_replacement`, `delegate_cache_released` |
| The cache during the delegate call (U6) | `delegate_during_eviction`, `delegate_during_removal` |
| Mutable and equal keys (U7) | `mutable_and_equal_keys` |
| Other limits, a negative cost beside other objects, the same object set again (U2, U4) | `limit_and_cost_extremes`, no golden yet |

Four holdout probes sample the count limit with a read, uneven costs, negative inputs and the
delegate on removal and replacement. Memory pressure is not probed.

## Not probed

The target takes the following. `limit_and_cost_extremes` has the inputs that would settle the
first three, and has no golden yet, so they are not verified against the oracle.

- A negative `countLimit` other than -1 reads back as its low 32 bits, and a positive one as
  written.
- An object of negative cost is evicted as one that alone passes the total limit, after every
  other object, and stays where there is no total limit.
- Setting a key again with the same object makes it the most recently used and takes the new
  cost (the probe gives no cost, so the new cost stays unprobed).

No probe has the inputs for these:

- The order of the calls at `removeAllObjects()` and at release is the least recently used
  first.
- Of the calls listed under "Ended the process", only `object(forKey:)` was run; each of the
  others would end an oracle probe if the statement holds.

## Out of scope

`evictsObjectsWithDiscardedContent` is declared and traps; `NSDiscardableContent` is not
declared, so no object is told to discard its content.
