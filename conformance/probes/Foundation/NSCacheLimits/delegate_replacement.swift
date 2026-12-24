// SPDX-License-Identifier: Apache-2.0
// What the delegate hears when a key that holds an object is set again.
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

func probe_Foundation_NSCacheLimits_delegate_replacement(_ r: Recorder) {
    let log = Log()
    let cache = NSCache<NSString, Item>()
    cache.delegate = log
    let first = Item("first")
    let second = Item("second")
    cache.setObject(first, forKey: "a")
    cache.setObject(second, forKey: "a")
    r.record("different", log.evicted)
    log.evicted = []
    cache.setObject(second, forKey: "a")
    r.record("same", log.evicted)
    r.record("held", cache.object(forKey: "a")?.label)
    withExtendedLifetime((log, first)) {}
}
