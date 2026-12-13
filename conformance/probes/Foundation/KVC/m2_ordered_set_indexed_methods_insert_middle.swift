// SPDX-License-Identifier: Apache-2.0
// M2: an insertion before the end through the ordered-set proxy, indexed methods available.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [String] = ["p", "q", "s"]
    var log: [String] = []
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inItemsAtIndex:) func insertObject(_ o: Any, inItemsAt i: Int) {
        log.append("insert:\(i)")
        store.insert(o as! String, at: i)
    }
    @objc(removeObjectFromItemsAtIndex:) func removeObjectFromItems(at i: Int) {
        log.append("remove:\(i)")
        store.remove(at: i)
    }
}

func probe_Foundation_KVC_m2_ordered_set_indexed_methods_insert_middle(_ r: Recorder) {
    let o = Idx()
    o.mutableOrderedSetValue(forKey: "items").insert("r", at: 2)
    r.record("log", o.log)
    r.record("store", o.store)
}
