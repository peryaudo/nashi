// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_a4_bridged_empty_options_E: RecoverableError {
    case a
    var recoveryOptions: [String] { [] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_a4_bridged_empty_options(_ r: Recorder) {
    let n = PE_a4_bridged_empty_options_E.a as NSError
    r.record("keys", n.userInfo.keys.sorted())
    r.record("localizedRecoveryOptions", n.localizedRecoveryOptions.map { [$0] } ?? [])
    r.record("recoveryAttempter_is_nil", n.recoveryAttempter == nil)
}
