// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_customnserror_errorUserInfo_E: CustomNSError {
    case a
}

func probe_Foundation_NSError_compile_customnserror_errorUserInfo(_ r: Recorder) {
    func info<T: CustomNSError>(_ value: T) -> [String: Any] { value.errorUserInfo }
    let f: (PE_compile_customnserror_errorUserInfo_E) -> [String: Any] = info
    let path: KeyPath<PE_compile_customnserror_errorUserInfo_E, [String: Any]> = \PE_compile_customnserror_errorUserInfo_E.errorUserInfo
    _ = f
    _ = path
    r.record("compiled", true)
}
