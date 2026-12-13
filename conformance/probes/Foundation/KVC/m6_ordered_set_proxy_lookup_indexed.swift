// SPDX-License-Identifier: Apache-2.0
// M6: member lookup, present, absent and duplicated, through an indexed-backed ordered-set proxy.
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

private func record(_ r: Recorder, _ p: NSMutableOrderedSet, _ member: String, _ key: String) {
    let i = p.index(of: member)
    r.record("contains_" + key, p.contains(member))
    r.record("found_" + key, i != NSNotFound)
    r.record("index_" + key, i == NSNotFound ? -1 : i)
}

func probe_Foundation_KVC_m6_ordered_set_proxy_lookup_indexed(_ r: Recorder) {
    let o = Idx()
    let p = o.mutableOrderedSetValue(forKey: "items")
    record(r, p, "s", "present")
    record(r, p, "zz", "absent")
    p.add("q")
    record(r, p, "q", "duplicate")
    r.record("count", p.count)
    r.record("element_3", p.count > 3 ? (p.object(at: 3) as? String ?? "?") : "none")
}
