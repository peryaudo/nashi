// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_b7_eq_always_true_E: CustomNSError, Hashable {
    let code: Int
    var errorCode: Int { code }
    static func == (lhs: PE_b7_eq_always_true_E, rhs: PE_b7_eq_always_true_E) -> Bool { true }
    func hash(into hasher: inout Hasher) {}
}

func probe_Foundation_NSError_b7_eq_always_true(_ r: Recorder) {
    let a = PE_b7_eq_always_true_E(code: 1) as NSError
    let b = PE_b7_eq_always_true_E(code: 2) as NSError
    r.record("equal", a == b)
    r.record("isEqual", [a.isEqual(b), b.isEqual(a)])
    r.record("hash_equal", a.hash == b.hash)
}
