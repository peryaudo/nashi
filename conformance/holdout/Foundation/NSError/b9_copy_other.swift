// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b9_copy_other_E: CustomNSError {
    case a
    var errorCode: Int { 99 }
}

func probe_Foundation_NSError_b9_copy_other(_ r: Recorder) {
    let n = PE_b9_copy_other_E.a as NSError
    r.record("identical", (n.copy() as AnyObject) === n)
}
