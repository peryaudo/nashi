// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_a5_attempter_identity_E: RecoverableError {
    case a
    var recoveryOptions: [String] { ["Retry"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_a5_attempter_identity(_ r: Recorder) {
    let n = PE_a5_attempter_identity_E.a as NSError
    let first = n.recoveryAttempter.map { $0 as AnyObject }
    let second = n.recoveryAttempter.map { $0 as AnyObject }
    r.record("both_nonnil", first != nil && second != nil)
    r.record("identical", first === second)
}
