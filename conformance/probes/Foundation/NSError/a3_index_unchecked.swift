// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_a3_index_unchecked_Log: @unchecked Sendable {
    var entries: [String] = []
}

struct PE_a3_index_unchecked_E: RecoverableError {
    let log: PE_a3_index_unchecked_Log
    var recoveryOptions: [String] { ["Retry", "Cancel"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool {
        log.entries.append(String(recoveryOptionIndex))
        return false
    }
}

func probe_Foundation_NSError_a3_index_unchecked(_ r: Recorder) {
    let log = PE_a3_index_unchecked_Log()
    let v = PE_a3_index_unchecked_E(log: log)
    for index in [-1, 99] {
        _ = v.attemptRecovery(optionIndex: index)
        v.attemptRecovery(optionIndex: index) { _ in }
    }
    r.record("received", log.entries)
}
