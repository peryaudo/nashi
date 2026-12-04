// SPDX-License-Identifier: Apache-2.0
// S6: keysOfEntries(passingTest:) with a block that sets the stop flag and answers false on its first call: result count and calls.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_s6_stop_answer_false(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4))])
    var calls = 0
    let keys = d.keysOfEntries(passingTest: { _, _, stop in
        calls += 1
        if calls == 1 {
            stop.pointee = true
            return false
        }
        return true
    })
    r.record("result_count", keys.count)
    r.record("calls", calls)
}
