// SPDX-License-Identifier: Apache-2.0
// M2: an insertion at the front uses the indexed method.
import Foundation
import ProbeKit

private final class Queue: NSObject {
    var store: [String] = ["b", "c"]
    var log: [String] = []
    @objc func countOfJobs() -> Int { store.count }
    @objc func objectInJobsAtIndex(_ i: Int) -> Any { store[i] }
    @objc(insertObject:inJobsAtIndex:) func insertObject(_ o: Any, inJobsAt i: Int) {
        log.append("insert:\(i)")
        store.insert(o as! String, at: i)
    }
    @objc(removeObjectFromJobsAtIndex:) func removeObjectFromJobs(at i: Int) {
        log.append("remove:\(i)")
        store.remove(at: i)
    }
}

func probe_Foundation_KVC_m2_indexed_methods_other(_ r: Recorder) {
    let o = Queue()
    o.mutableArrayValue(forKey: "jobs").insert("a", at: 0)
    r.record("log", o.log)
    r.record("store", o.store)
}
