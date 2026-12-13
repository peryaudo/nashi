// SPDX-License-Identifier: Apache-2.0
// M2: a removal through the ordered-set proxy, only the NSIndexSet methods available.
import Foundation
import ProbeKit

private final class Many: NSObject {
    var store: [String] = ["p", "q", "s"]
    var log: [String] = []
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertItems:atIndexes:) func insertItems(_ objects: NSArray, at indexes: NSIndexSet) {
        let values = objects.compactMap { $0 as? String }
        var positions: [Int] = []
        indexes.enumerate { i, _ in positions.append(i) }
        log.append("insert:\(positions):\(values)")
        for (i, v) in zip(positions, values) { store.insert(v, at: i) }
    }
    @objc(removeItemsAtIndexes:) func removeItems(at indexes: NSIndexSet) {
        var positions: [Int] = []
        indexes.enumerate { i, _ in positions.append(i) }
        log.append("remove:\(positions)")
        for i in positions.reversed() { store.remove(at: i) }
    }
}

func probe_Foundation_KVC_m2_ordered_set_index_set_methods_remove_at(_ r: Recorder) {
    let o = Many()
    o.mutableOrderedSetValue(forKey: "items").removeObject(at: 1)
    r.record("log", o.log)
    r.record("store", o.store)
}
