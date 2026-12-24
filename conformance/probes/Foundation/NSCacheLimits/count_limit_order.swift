// SPDX-License-Identifier: Apache-2.0
// Count limit of 2 with the first object read, or set again, before the third.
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

private enum Step {
    case set(String, Int?)
    case read(String)
}

private func scenario(_ r: Recorder, _ tag: String, count: Int? = nil, total: Int? = nil,
                      _ steps: [Step]) {
    var keys: [String] = []
    for case .set(let key, _) in steps where !keys.contains(key) { keys.append(key) }
    for (index, step) in steps.enumerated() {
        guard case .set = step else { continue }
        let log = Log()
        let cache = NSCache<NSString, Item>()
        cache.delegate = log
        if let count { cache.countLimit = count }
        if let total { cache.totalCostLimit = total }
        for (position, earlier) in steps[0...index].enumerated() {
            switch earlier {
            case .set(let key, let cost):
                let item = Item("\(key)\(position)")
                if let cost {
                    cache.setObject(item, forKey: key as NSString, cost: cost)
                } else {
                    cache.setObject(item, forKey: key as NSString)
                }
            case .read(let key):
                _ = cache.object(forKey: key as NSString)
            }
        }
        r.record("\(tag)_step\(index)_evicted", log.evicted)
        r.record("\(tag)_step\(index)_held",
                 keys.filter { cache.object(forKey: $0 as NSString) != nil })
        withExtendedLifetime(log) {}
    }
}

func probe_Foundation_NSCacheLimits_count_limit_order(_ r: Recorder) {
    scenario(r, "read", count: 2, [.set("a", nil), .set("b", nil), .read("a"), .set("c", nil)])
    scenario(r, "again", count: 2, [.set("a", nil), .set("b", nil), .set("a", nil), .set("c", nil)])
}
