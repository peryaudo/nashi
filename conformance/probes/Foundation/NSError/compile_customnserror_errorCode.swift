// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_customnserror_errorCode_E: CustomNSError {
    case a
}

func probe_Foundation_NSError_compile_customnserror_errorCode(_ r: Recorder) {
    func code<T: CustomNSError>(_ value: T) -> Int { value.errorCode }
    let f: (PE_compile_customnserror_errorCode_E) -> Int = code
    let path: KeyPath<PE_compile_customnserror_errorCode_E, Int> = \PE_compile_customnserror_errorCode_E.errorCode
    _ = f
    _ = path
    r.record("compiled", true)
}
