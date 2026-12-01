// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_protocol_CustomNSError_E: CustomNSError {
    case a
}

func probe_Foundation_NSError_compile_protocol_CustomNSError(_ r: Recorder) {
    func require<T: CustomNSError>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(PE_compile_protocol_CustomNSError_E.self))
}
