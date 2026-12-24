// SPDX-License-Identifier: Apache-2.0
// What the delegate hears from calls that drop or replace objects.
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

func probe_Foundation_NSCacheLimits_listener_notices_for_explicit_drops(_ r: Recorder) {
    let log = Log()
    let cache = NSCache<NSNumber, Item>()
    cache.delegate = log
    cache.removeAllObjects()
    r.record("empty", log.evicted)
    for number in 1...5 { cache.setObject(Item("n\(number)"), forKey: NSNumber(value: number), cost: number) }
    cache.setObject(Item("other"), forKey: 2)
    r.record("replaced", log.evicted)
    log.evicted = []
    cache.removeObject(forKey: 4)
    cache.removeObject(forKey: 4)
    r.record("twice", log.evicted)
    log.evicted = []
    cache.removeAllObjects()
    r.record("rest", log.evicted.sorted())
    withExtendedLifetime(log) {}
}
