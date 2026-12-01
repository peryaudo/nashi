// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_localizederror_recoverySuggestion_E: LocalizedError {
    case a
}

func probe_Foundation_NSError_compile_localizederror_recoverySuggestion(_ r: Recorder) {
    func member<T: LocalizedError>(_ value: T) -> String? { value.recoverySuggestion }
    let f: (PE_compile_localizederror_recoverySuggestion_E) -> String? = member
    let path: KeyPath<PE_compile_localizederror_recoverySuggestion_E, String?> = \PE_compile_localizederror_recoverySuggestion_E.recoverySuggestion
    _ = f
    _ = path
    r.record("compiled", true)
}
