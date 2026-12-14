// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_errorDomain(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = URLError.errorDomain
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
