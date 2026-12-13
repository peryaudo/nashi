// SPDX-License-Identifier: Apache-2.0
// M0: removeLastObject on an empty array proxy backed by indexed methods.
import Foundation
import ProbeKit


private final class H: NSObject {
    var log: [String] = []
    var store: [String] = []
    @objc func countOfItems() -> Int { store.count }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { store[i] }
    @objc func insertObject(_ o: Any, inItemsAtIndex i: Int) { log.append("insert"); store.insert(o as! String, at: i) }
    @objc func removeObjectFromItemsAtIndex(_ i: Int) { log.append("remove:\(i)"); store.remove(at: i) }
}

func probe_Foundation_KVC_m0_remove_last_indexed_empty(_ r: Recorder) {
    let o = H()
    let p = o.mutableArrayValue(forKey: "items")
    r.record("count_before", p.count)
    p.removeLastObject()
    r.record("count_after", p.count)
    r.record("log", o.log)
}
