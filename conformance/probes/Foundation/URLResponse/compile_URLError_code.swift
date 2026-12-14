// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_code(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError, URLError.Code> = \URLError.code
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
