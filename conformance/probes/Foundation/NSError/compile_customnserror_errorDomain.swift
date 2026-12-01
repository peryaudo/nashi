// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_compile_customnserror_errorDomain_E: CustomNSError {
    case a
}

func probe_Foundation_NSError_compile_customnserror_errorDomain(_ r: Recorder) {
    func domain<T: CustomNSError>(_ type: T.Type) -> String { T.errorDomain }
    let f: (PE_compile_customnserror_errorDomain_E.Type) -> String = domain
    _ = f
    r.record("compiled", true)
}
