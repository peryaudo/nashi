// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_a1_default_handler_other_Log: @unchecked Sendable {
    var entries: [String] = []
}

struct PE_a1_default_handler_other_E: RecoverableError {
    let log: PE_a1_default_handler_other_Log
    var recoveryOptions: [String] { ["Retry", "Cancel"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool {
        log.entries.append("method \(recoveryOptionIndex)")
        return recoveryOptionIndex == 0
    }
}

func probe_Foundation_NSError_a1_default_handler_other(_ r: Recorder) {
    let log = PE_a1_default_handler_other_Log()
    let v = PE_a1_default_handler_other_E(log: log)
    for index in [2, 0] {
        log.entries = []
        v.attemptRecovery(optionIndex: index) { ok in
            log.entries.append("handler \(ok)")
        }
        log.entries.append("returned")
        r.record("index_\(index)", log.entries)
    }
}
