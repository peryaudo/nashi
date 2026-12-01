// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_protocol_LocalizedError_E: LocalizedError {
    case a
}

func probe_Foundation_NSError_compile_protocol_LocalizedError(_ r: Recorder) {
    func require<T: LocalizedError>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(PE_compile_protocol_LocalizedError_E.self))
}
