// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_customnserror_errorCode_rawvalue_E: Int, CustomNSError {
    case a = 3
}

func probe_Foundation_NSError_compile_customnserror_errorCode_rawvalue(_ r: Recorder) {
    let path: KeyPath<PE_compile_customnserror_errorCode_rawvalue_E, Int> = \PE_compile_customnserror_errorCode_rawvalue_E.errorCode
    _ = path
    r.record("compiled", true)
}
