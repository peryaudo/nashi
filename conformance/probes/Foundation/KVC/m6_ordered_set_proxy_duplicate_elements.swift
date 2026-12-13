// SPDX-License-Identifier: Apache-2.0
// M6: count and elements after adding a present member through an indexed-backed ordered-set proxy.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [String] = ["p", "q", "s"]
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inItemsAtIndex:) func insertObject(_ o: Any, inItemsAt i: Int) {
        store.insert(o as! String, at: i)
    }
    @objc(removeObjectFromItemsAtIndex:) func removeObjectFromItems(at i: Int) {
        store.remove(at: i)
    }
}

func probe_Foundation_KVC_m6_ordered_set_proxy_duplicate_elements(_ r: Recorder) {
    let o = Idx()
    let p = o.mutableOrderedSetValue(forKey: "items")
    p.add("q")
    r.record("count", p.count)
    r.record("elements", (0..<p.count).map { p.object(at: $0) as? String ?? "?" })
}
