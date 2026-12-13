// SPDX-License-Identifier: Apache-2.0
// M4: only the indexed getters exist; the array proxy is read.
import Foundation
import ProbeKit

private final class Getters: NSObject {
    @objc func countOfItems() -> Int { 3 }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { i * 10 }
}

func probe_Foundation_KVC_m4_indexed_getters_only(_ r: Recorder) {
    let o = Getters()
    let p = o.mutableArrayValue(forKey: "items")
    r.record("count", p.count)
    r.record("first", p.count > 0 ? (p.object(at: 0) as? Int) : nil)
    r.record("last", p.count > 2 ? (p.object(at: 2) as? Int) : nil)
}
