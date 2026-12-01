// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_localizederror_helpAnchor_E: LocalizedError {
    case a
}

func probe_Foundation_NSError_compile_localizederror_helpAnchor(_ r: Recorder) {
    func member<T: LocalizedError>(_ value: T) -> String? { value.helpAnchor }
    let f: (PE_compile_localizederror_helpAnchor_E) -> String? = member
    let path: KeyPath<PE_compile_localizederror_helpAnchor_E, String?> = \PE_compile_localizederror_helpAnchor_E.helpAnchor
    _ = f
    _ = path
    r.record("compiled", true)
}
