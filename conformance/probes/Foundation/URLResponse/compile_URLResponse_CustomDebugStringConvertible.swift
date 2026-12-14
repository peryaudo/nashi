// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_CustomDebugStringConvertible(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: CustomDebugStringConvertible>(_ type: T.Type) {}
        require(URLResponse.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
