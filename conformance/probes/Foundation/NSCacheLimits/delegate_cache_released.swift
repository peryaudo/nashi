// SPDX-License-Identifier: Apache-2.0
// What the delegate hears when a cache holding objects is released.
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

func probe_Foundation_NSCacheLimits_delegate_cache_released(_ r: Recorder) {
    let log = Log()
    weak var released: NSCache<NSString, Item>?
    autoreleasepool {
        let cache = NSCache<NSString, Item>()
        cache.delegate = log
        cache.setObject(Item("a"), forKey: "a")
        cache.setObject(Item("b"), forKey: "b")
        released = cache
    }
    r.record("released", released == nil)
    r.record("heard", log.evicted.sorted())
}
