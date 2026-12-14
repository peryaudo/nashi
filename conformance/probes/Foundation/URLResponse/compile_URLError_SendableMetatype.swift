// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_SendableMetatype(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: SendableMetatype>(_ type: T.Type) {}
        require(URLError.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
