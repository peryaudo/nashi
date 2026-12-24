<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSCacheLimits

Spec memo for the class `NSCache` and the protocol `NSCacheDelegate`. Every statement under
"Documented behavior" is an own-words summary of the cited page. The area has no goldens yet:
what "Unspecified" lists is what the target does until the oracle records it.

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

The open source orders entries by cost, evicts at once in `setObject`, holds its delegate
weakly, takes a negative cost as 0 and does not tell the delegate of removals. It describes
another platform's implementation. The target, the simulator unprobed:

- U1. A limit passed by `setObject` evicts at once, the object set longest ago first, until both
  limits hold; this may be the object just set.
- U2. A negative limit is no limit; a negative cost is 0.
- U3. Lowering a limit evicts nothing until the next `setObject`.
- U4. Reading an object does not change the order; setting a key again makes it the newest.
- U5. The delegate hears of evictions, of `removeObject(forKey:)` of a present key, of each
  object at `removeAllObjects()` and of a value replaced under its key, one call per object.
  It hears nothing when the cache is deallocated.
- U6. During the call the object is already gone, and the delegate may use the cache.

## Probes

No golden exists yet. The public probes of `conformance/probes/Foundation/NSCacheLimits/`:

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
| Mutable and equal keys (item 1) | `mutable_and_equal_keys` |

Four holdout probes sample the count limit with a read, uneven costs, negative inputs and the
delegate on removal and replacement. Memory pressure is not probed.

## Out of scope

`evictsObjectsWithDiscardedContent` is declared and traps; `NSDiscardableContent` is not
declared, so no object is told to discard its content.
