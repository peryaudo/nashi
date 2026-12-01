// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_a2_own_handler_Log: @unchecked Sendable {
    var entries: [String] = []
}

struct PE_a2_own_handler_E: RecoverableError {
    let log: PE_a2_own_handler_Log
    var recoveryOptions: [String] { ["Retry"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool {
        log.entries.append("bool \(recoveryOptionIndex)")
        return true
    }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void) {
        log.entries.append("own \(recoveryOptionIndex)")
        handler(false)
    }
}

func probe_Foundation_NSError_a2_own_handler(_ r: Recorder) {
    let log = PE_a2_own_handler_Log()
    let v = PE_a2_own_handler_E(log: log)
    v.attemptRecovery(optionIndex: 0) { ok in
        log.entries.append("handler \(ok)")
    }
    r.record("log", log.entries)
}
