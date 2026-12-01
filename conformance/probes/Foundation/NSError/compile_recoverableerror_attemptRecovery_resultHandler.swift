// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_compile_recoverableerror_attemptRecovery_resultHandler_E: RecoverableError {
    var recoveryOptions: [String] { ["A"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_compile_recoverableerror_attemptRecovery_resultHandler(_ r: Recorder) {
    func attempt<T: RecoverableError>(_ value: T, _ index: Int, _ handler: @escaping (Bool) -> Void) {
        value.attemptRecovery(optionIndex: index, resultHandler: handler)
    }
    let f: (PE_compile_recoverableerror_attemptRecovery_resultHandler_E, Int, @escaping (Bool) -> Void) -> Void = attempt
    _ = f
    r.record("compiled", true)
}
