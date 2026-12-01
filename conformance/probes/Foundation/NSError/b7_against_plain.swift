// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b7_against_plain_E: Error, Hashable {
    case a, b
}

func probe_Foundation_NSError_b7_against_plain(_ r: Recorder) {
    let a = PE_b7_against_plain_E.b as NSError
    let b = NSError(domain: a.domain, code: a.code)
    r.record("equal", a == b)
    r.record("isEqual", [a.isEqual(b), b.isEqual(a)])
    r.record("hash_equal", a.hash == b.hash)
}
