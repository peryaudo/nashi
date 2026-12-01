// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_compile_recoverableerror_recoveryOptions_E: RecoverableError {
    var recoveryOptions: [String] { ["A"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_compile_recoverableerror_recoveryOptions(_ r: Recorder) {
    func options<T: RecoverableError>(_ value: T) -> [String] { value.recoveryOptions }
    let f: (PE_compile_recoverableerror_recoveryOptions_E) -> [String] = options
    _ = f
    r.record("compiled", true)
}
