// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b9_copy_E: Error {
    case a
}

func probe_Foundation_NSError_b9_copy(_ r: Recorder) {
    let n = PE_b9_copy_E.a as NSError
    r.record("identical", (n.copy() as AnyObject) === n)
}
