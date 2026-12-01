// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

struct PE_compile_protocol_RecoverableError_E: RecoverableError {
    var recoveryOptions: [String] { ["A"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

func probe_Foundation_NSError_compile_protocol_RecoverableError(_ r: Recorder) {
    func require<T: RecoverableError>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(PE_compile_protocol_RecoverableError_E.self))
}
