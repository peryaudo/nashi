// SPDX-License-Identifier: Apache-2.0
// What the delegate hears when objects are removed by a call.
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

func probe_Foundation_NSCacheLimits_delegate_removals(_ r: Recorder) {
    let log = Log()
    let cache = NSCache<NSString, Item>()
    cache.delegate = log
    for key in ["a", "b", "c", "d"] { cache.setObject(Item(key), forKey: key as NSString) }
    cache.removeObject(forKey: "d")
    r.record("present", log.evicted)
    log.evicted = []
    cache.removeObject(forKey: "missing")
    r.record("absent", log.evicted)
    log.evicted = []
    cache.removeAllObjects()
    r.record("all", log.evicted.sorted())
    let keys: [String] = ["a", "b", "c"]
    r.record("held", keys.filter { cache.object(forKey: $0 as NSString) != nil })
    withExtendedLifetime(log) {}
}
