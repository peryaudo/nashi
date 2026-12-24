// SPDX-License-Identifier: Apache-2.0
// A mutable key that changes after use, and an equal but distinct key.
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

func probe_Foundation_NSCacheLimits_mutable_and_equal_keys(_ r: Recorder) {
    let log = Log()
    let cache = NSCache<NSString, Item>()
    cache.delegate = log
    let key = NSMutableString(string: "a key that is long enough")
    let original: NSString = "a key that is long enough"
    cache.setObject(Item("v1"), forKey: key)
    r.record("equal_lookup", cache.object(forKey: original)?.label)
    key.append(" and longer")
    r.record("old_text_after_change", cache.object(forKey: original)?.label)
    r.record("new_text_after_change", cache.object(forKey: "a key that is long enough and longer")?.label)
    r.record("same_key_after_change", cache.object(forKey: key)?.label)

    let one = NSMutableString(string: "another key of some length")
    let two = NSMutableString(string: "another key of some length")
    cache.setObject(Item("w1"), forKey: one)
    cache.setObject(Item("w2"), forKey: two)
    r.record("heard", log.evicted)
    r.record("first_key", cache.object(forKey: one)?.label)
    r.record("second_key", cache.object(forKey: two)?.label)
    cache.removeObject(forKey: one)
    r.record("second_after_remove", cache.object(forKey: two)?.label)
    withExtendedLifetime(log) {}
}
