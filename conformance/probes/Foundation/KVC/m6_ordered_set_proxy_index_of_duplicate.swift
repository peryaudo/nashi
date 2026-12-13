// SPDX-License-Identifier: Apache-2.0
// M6: `index(of:)` for a member that indexed accessors already hold at two positions.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [String] = ["p", "q", "s", "q"]
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inItemsAtIndex:) func insertObject(_ o: Any, inItemsAt i: Int) {
        store.insert(o as! String, at: i)
    }
    @objc(removeObjectFromItemsAtIndex:) func removeObjectFromItems(at i: Int) {
        store.remove(at: i)
    }
}

func probe_Foundation_KVC_m6_ordered_set_proxy_index_of_duplicate(_ r: Recorder) {
    let o = Idx()
    let p = o.mutableOrderedSetValue(forKey: "items")
    let i = p.index(of: "q")
    r.record("index", i == NSNotFound ? -1 : i)
}
