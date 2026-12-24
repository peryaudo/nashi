// SPDX-License-Identifier: Apache-2.0
// Limits lowered below what the cache holds.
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

private func lower(_ r: Recorder, _ tag: String, _ before: Int, _ after: Int,
                   _ limit: ReferenceWritableKeyPath<NSCache<NSString, Item>, Int>,
                   costs: [Int]) {
    let keys = ["a", "b", "c", "d"]
    for setsAgain in [false, true] {
        let log = Log()
        let cache = NSCache<NSString, Item>()
        cache.delegate = log
        cache[keyPath: limit] = before
        for (key, cost) in zip(keys, costs) {
            cache.setObject(Item(key), forKey: key as NSString, cost: cost)
        }
        cache[keyPath: limit] = after
        if setsAgain { cache.setObject(Item("d"), forKey: "d", cost: 1) }
        let stage = setsAgain ? "\(tag)_next_set" : "\(tag)_assigned"
        r.record("\(stage)_evicted", log.evicted)
        r.record("\(stage)_held", keys.filter { cache.object(forKey: $0 as NSString) != nil })
        withExtendedLifetime(log) {}
    }
}

func probe_Foundation_NSCacheLimits_limit_lowered(_ r: Recorder) {
    lower(r, "count", 3, 1, \.countLimit, costs: [0, 0, 0])
    lower(r, "total", 10, 3, \.totalCostLimit, costs: [2, 2, 2])
}
