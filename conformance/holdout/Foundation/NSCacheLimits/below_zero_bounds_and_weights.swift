// SPDX-License-Identifier: Apache-2.0
// Negative limits and costs of other sizes.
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

func probe_Foundation_NSCacheLimits_below_zero_bounds_and_weights(_ r: Recorder) {
    scenario(r, "bounds", count: -7, total: -20, [.set("p", 5), .set("q", 5), .set("s", 5)])
    scenario(r, "weights", total: 6, [.set("p", -2), .set("q", -9), .set("s", 6), .set("t", 1)])
}
