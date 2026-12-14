// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_init_labels__userInfo(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLError.Code, [String: Any]) -> URLError = URLError.init(_:userInfo:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
