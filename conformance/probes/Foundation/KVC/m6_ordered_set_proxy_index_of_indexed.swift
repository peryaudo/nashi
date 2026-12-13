// SPDX-License-Identifier: Apache-2.0
// M6: `index(of:)` for a present and an absent member on an indexed-backed ordered-set proxy.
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

func probe_Foundation_KVC_m6_ordered_set_proxy_index_of_indexed(_ r: Recorder) {
    let o = Idx()
    let p = o.mutableOrderedSetValue(forKey: "items")
    let present = p.index(of: "s")
    r.record("present", present == NSNotFound ? -1 : present)
    let absent = p.index(of: "zz")
    r.record("absent", absent == NSNotFound ? -1 : absent)
}
