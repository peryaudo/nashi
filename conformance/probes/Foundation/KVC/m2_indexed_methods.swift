// SPDX-License-Identifier: Apache-2.0
// M2: the indexed mutation methods run for the array proxy.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [Int] = [1]
    var log: [String] = []
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inItemsAtIndex:) func insertObject(_ o: Any, inItemsAt i: Int) {
        log.append("insert")
        store.insert(o as! Int, at: i)
    }
    @objc(removeObjectFromItemsAtIndex:) func removeObjectFromItems(at i: Int) {
        log.append("remove")
        store.remove(at: i)
    }
}

func probe_Foundation_KVC_m2_indexed_methods(_ r: Recorder) {
    let o = Idx()
    let p = o.mutableArrayValue(forKey: "items")
    p.add(7)
    r.record("log", o.log)
    r.record("store", o.store)
}
