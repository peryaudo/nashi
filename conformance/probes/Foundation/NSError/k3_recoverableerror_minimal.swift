// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_k3_recoverableerror_minimal_E: RecoverableError {
    case a
    var recoveryOptions: [String] { ["K3"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { recoveryOptionIndex == 0 }
}

func probe_Foundation_NSError_k3_recoverableerror_minimal(_ r: Recorder) {
    r.record("recoveryOptions", PE_k3_recoverableerror_minimal_E.a.recoveryOptions)
}
