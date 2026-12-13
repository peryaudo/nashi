// SPDX-License-Identifier: Apache-2.0
// M6: count and element access through an indexed-backed ordered-set proxy around edits.
import Foundation
import ProbeKit

private final class Idx: NSObject {
    var store: [String] = ["k", "m", "n", "v"]
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inItemsAtIndex:) func insertObject(_ o: Any, inItemsAt i: Int) {
        store.insert(o as! String, at: i)
    }
    @objc(removeObjectFromItemsAtIndex:) func removeObjectFromItems(at i: Int) {
        store.remove(at: i)
    }
}

private func record(_ r: Recorder, _ p: NSMutableOrderedSet, _ stage: String) {
    r.record("count_" + stage, p.count)
    r.record("elements_" + stage, (0..<p.count).map { p.object(at: $0) as? String ?? "?" })
    r.record("first_" + stage, p.firstObject as? String ?? "nil")
    r.record("last_" + stage, p.lastObject as? String ?? "nil")
}

func probe_Foundation_KVC_m6_ordered_set_proxy_reads_indexed_other(_ r: Recorder) {
    let o = Idx()
    let p = o.mutableOrderedSetValue(forKey: "items")
    record(r, p, "before")
    p.insert("z", at: 4)
    record(r, p, "inserted")
    p.removeObject(at: 2)
    record(r, p, "removed")
}
