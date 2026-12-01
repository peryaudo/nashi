// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_a6_not_recoverable_other_Plain: Error {
    let x = 1
}

enum PE_a6_not_recoverable_other_Localized: LocalizedError {
    case a
    var failureReason: String? { "A6-REASON" }
}

func probe_Foundation_NSError_a6_not_recoverable_other(_ r: Recorder) {
    let p = PE_a6_not_recoverable_other_Plain() as NSError
    let l = PE_a6_not_recoverable_other_Localized.a as NSError
    r.record("plain", [p.localizedRecoveryOptions == nil, p.recoveryAttempter == nil])
    r.record("localized", [l.localizedRecoveryOptions == nil, l.recoveryAttempter == nil])
}
