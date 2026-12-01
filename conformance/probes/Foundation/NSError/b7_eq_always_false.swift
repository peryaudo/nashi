// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_b7_eq_always_false_E: CustomNSError, Hashable {
    let code: Int
    var errorCode: Int { code }
    static func == (lhs: PE_b7_eq_always_false_E, rhs: PE_b7_eq_always_false_E) -> Bool { false }
    func hash(into hasher: inout Hasher) {}
}

func probe_Foundation_NSError_b7_eq_always_false(_ r: Recorder) {
    let a = PE_b7_eq_always_false_E(code: 1) as NSError
    let b = PE_b7_eq_always_false_E(code: 1) as NSError
    r.record("equal", a == b)
    r.record("isEqual", [a.isEqual(b), b.isEqual(a)])
    r.record("hash_equal", a.hash == b.hash)
}
