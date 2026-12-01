// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_a7_options_both_E: RecoverableError, LocalizedError, CustomNSError {
    case a
    var errorUserInfo: [String: Any] { [NSLocalizedRecoveryOptionsErrorKey: ["FROM-USERINFO"]] }
    var recoveryOptions: [String] { ["FROM-PROTOCOL"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_a7_options_both(_ r: Recorder) {
    let n = PE_a7_options_both_E.a as NSError
    r.record("userInfo_value", n.userInfo[NSLocalizedRecoveryOptionsErrorKey] as? [String] ?? ["<absent>"])
    r.record("localizedRecoveryOptions", n.localizedRecoveryOptions.map { [$0] } ?? [])
}
