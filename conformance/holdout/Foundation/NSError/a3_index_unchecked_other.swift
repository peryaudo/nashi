// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_a3_index_unchecked_other_Log: @unchecked Sendable {
    var entries: [String] = []
}

struct PE_a3_index_unchecked_other_E: RecoverableError {
    let log: PE_a3_index_unchecked_other_Log
    var recoveryOptions: [String] { ["Retry", "Cancel"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool {
        log.entries.append(String(recoveryOptionIndex))
        return false
    }
}

func probe_Foundation_NSError_a3_index_unchecked_other(_ r: Recorder) {
    let log = PE_a3_index_unchecked_other_Log()
    let v = PE_a3_index_unchecked_other_E(log: log)
    for index in [Int.min, 2] {
        _ = v.attemptRecovery(optionIndex: index)
        v.attemptRecovery(optionIndex: index) { _ in }
    }
    r.record("received", log.entries)
}
