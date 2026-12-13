// SPDX-License-Identifier: Apache-2.0
// M2: a removal before the end through the array proxy uses the indexed method.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [Int] = [5, 6, 8]
    var log: [String] = []
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inItemsAtIndex:) func insertObject(_ o: Any, inItemsAt i: Int) {
        log.append("insert:\(i)")
        store.insert(o as! Int, at: i)
    }
    @objc(removeObjectFromItemsAtIndex:) func removeObjectFromItems(at i: Int) {
        log.append("remove:\(i)")
        store.remove(at: i)
    }
}

func probe_Foundation_KVC_m2_indexed_methods_remove_at(_ r: Recorder) {
    let o = Idx()
    o.mutableArrayValue(forKey: "items").removeObject(at: 1)
    r.record("log", o.log)
    r.record("store", o.store)
}
