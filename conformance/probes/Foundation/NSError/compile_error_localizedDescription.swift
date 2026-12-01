// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_error_localizedDescription_E: Error {
    case a
}

func probe_Foundation_NSError_compile_error_localizedDescription(_ r: Recorder) {
    func describe(_ error: any Error) -> String { error.localizedDescription }
    let f: (any Error) -> String = describe
    let path: KeyPath<PE_compile_error_localizedDescription_E, String> = \PE_compile_error_localizedDescription_E.localizedDescription
    _ = f
    _ = path
    r.record("compiled", true)
}
