// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_b7_not_equatable_struct_E: Error {
    let x: Int
}

func probe_Foundation_NSError_b7_not_equatable_struct(_ r: Recorder) {
    let a = PE_b7_not_equatable_struct_E(x: 1) as NSError
    let b = PE_b7_not_equatable_struct_E(x: 1) as NSError
    r.record("equal", a == b)
    r.record("isEqual", [a.isEqual(b), b.isEqual(a)])
    r.record("hash_equal", a.hash == b.hash)
}
