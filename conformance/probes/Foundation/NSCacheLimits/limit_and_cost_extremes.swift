// SPDX-License-Identifier: Apache-2.0
// Far-off count limits, a negative cost beside other objects, and the same object set again.
import Foundation
import ProbeKit

private final class Item: NSObject {
    let label: String
    init(_ label: String) { self.label = label }
}

private final class Log: NSObject, NSCacheDelegate {
    var evicted: [String] = []
    func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any) {
        evicted.append((obj as? Item)?.label ?? "other")
    }
}

// The calls are recorded before the keys are read.
private func finish(_ r: Recorder, _ tag: String, _ log: Log, _ cache: NSCache<NSString, Item>) {
    r.record("\(tag)_evicted", log.evicted)
    let keys: [String] = ["a", "b", "c"]
    r.record("\(tag)_held", keys.filter { cache.object(forKey: $0 as NSString) != nil })
    withExtendedLifetime(log) {}
}

func probe_Foundation_NSCacheLimits_limit_and_cost_extremes(_ r: Recorder) {
    for (tag, limit) in [("minus_two", -2), ("two_to_32", 4_294_967_296),
                         ("two_to_32_plus_one", 4_294_967_297), ("int_max", Int.max)] {
        let log = Log()
        let cache = NSCache<NSString, Item>()
        cache.delegate = log
        cache.countLimit = limit
        r.record("\(tag)_read_back", cache.countLimit)
        for key in ["a", "b", "c"] { cache.setObject(Item(key), forKey: key as NSString) }
        finish(r, tag, log, cache)
    }

    for (tag, limit) in [("negative_cost_limited", 10), ("negative_cost_unlimited", 0)] {
        let log = Log()
        let cache = NSCache<NSString, Item>()
        cache.delegate = log
        cache.totalCostLimit = limit
        cache.setObject(Item("a"), forKey: "a", cost: 3)
        cache.setObject(Item("b"), forKey: "b", cost: 3)
        cache.setObject(Item("c"), forKey: "c", cost: -5)
        finish(r, tag, log, cache)
    }

    let log = Log()
    let cache = NSCache<NSString, Item>()
    cache.delegate = log
    cache.countLimit = 2
    let first = Item("a")
    cache.setObject(first, forKey: "a")
    cache.setObject(Item("b"), forKey: "b")
    cache.setObject(first, forKey: "a")
    r.record("identical_again", log.evicted)
    cache.setObject(Item("c"), forKey: "c")
    finish(r, "identical_then_third", log, cache)
}
