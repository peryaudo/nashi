// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_compile_recoverableerror_attemptRecovery_E: RecoverableError {
    var recoveryOptions: [String] { ["A"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_compile_recoverableerror_attemptRecovery(_ r: Recorder) {
    func attempt<T: RecoverableError>(_ value: T, _ index: Int) -> Bool { value.attemptRecovery(optionIndex: index) }
    let f: (PE_compile_recoverableerror_attemptRecovery_E, Int) -> Bool = attempt
    _ = f
    r.record("compiled", true)
}
