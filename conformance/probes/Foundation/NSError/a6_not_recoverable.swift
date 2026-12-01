// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_a6_not_recoverable_Plain: Error {
    case a
}

enum PE_a6_not_recoverable_Localized: LocalizedError {
    case a
    var errorDescription: String? { "A6-DESC" }
}

func probe_Foundation_NSError_a6_not_recoverable(_ r: Recorder) {
    let p = PE_a6_not_recoverable_Plain.a as NSError
    let l = PE_a6_not_recoverable_Localized.a as NSError
    r.record("plain", [p.localizedRecoveryOptions == nil, p.recoveryAttempter == nil])
    r.record("localized", [l.localizedRecoveryOptions == nil, l.recoveryAttempter == nil])
}
