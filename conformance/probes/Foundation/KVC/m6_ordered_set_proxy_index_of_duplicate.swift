// SPDX-License-Identifier: Apache-2.0
// M6: `index(of:)` for a twice-held member; the lookup accessor answers the later position.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [String] = ["p", "q", "s", "q"]
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    var lookups = 0
    @objc(indexInItemsOfObject:) func indexInItems(of o: Any) -> Int {
        lookups += 1
        return store.lastIndex(of: o as! String) ?? NSNotFound
    }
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
    r.record("asked_accessor", o.lookups > 0)
}
