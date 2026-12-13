// SPDX-License-Identifier: Apache-2.0
// M6: `index(of:)` on an ordered-set proxy over indexed accessors with `indexInItemsOfObject:`.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [String] = ["p", "q", "s"]
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    var lookups = 0
    @objc(indexInItemsOfObject:) func indexInItems(of o: Any) -> Int {
        lookups += 1
        return store.firstIndex(of: o as! String) ?? NSNotFound
    }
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
    r.record("present_asked_accessor", o.lookups > 0)
    o.lookups = 0
    let absent = p.index(of: "zz")
    r.record("absent", absent == NSNotFound ? -1 : absent)
    r.record("absent_asked_accessor", o.lookups > 0)
}
