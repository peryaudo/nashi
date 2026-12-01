// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b7_payloads_differ_other_E: Error, Hashable {
    case a, b
    case p(Int)
}

func probe_Foundation_NSError_b7_payloads_differ_other(_ r: Recorder) {
    let a = PE_b7_payloads_differ_other_E.p(0) as NSError
    let b = PE_b7_payloads_differ_other_E.p(-1) as NSError
    r.record("equal", a == b)
    r.record("isEqual", [a.isEqual(b), b.isEqual(a)])
    r.record("hash_equal", a.hash == b.hash)
}
