// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_userInfo(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError, [String : Any]> = \URLError.userInfo
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
