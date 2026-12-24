// SPDX-License-Identifier: Apache-2.0
// The cache as the delegate sees it during an eviction by the count limit.
import Foundation
import ProbeKit

private final class Item: NSObject {
    let label: String
    init(_ label: String) { self.label = label }
}

private final class Look: NSObject, NSCacheDelegate {
    var mine: NSCache<NSString, Item>?
    var same: [Bool] = []
    var names: [String] = []
    var answers: [String] = []
    func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any) {
        guard let item = obj as? Item else { return }
        same.append((cache as AnyObject) === mine)
        names.append(cache.name)
        let held = cache.object(forKey: item.label as NSString) as? Item
        answers.append(held?.label ?? "nil")
    }
}

func probe_Foundation_NSCacheLimits_delegate_during_eviction(_ r: Recorder) {
    let look = Look()
    let cache = NSCache<NSString, Item>()
    cache.name = "watched"
    cache.delegate = look
    look.mine = cache
    cache.countLimit = 1
    cache.setObject(Item("a"), forKey: "a")
    cache.setObject(Item("b"), forKey: "b")
    r.record("same_cache", look.same)
    r.record("name", look.names)
    r.record("answer", look.answers)
    look.mine = nil
    withExtendedLifetime(look) {}
}
