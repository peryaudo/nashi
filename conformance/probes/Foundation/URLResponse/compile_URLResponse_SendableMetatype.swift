// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_SendableMetatype(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: SendableMetatype>(_ type: T.Type) {}
        require(URLResponse.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
