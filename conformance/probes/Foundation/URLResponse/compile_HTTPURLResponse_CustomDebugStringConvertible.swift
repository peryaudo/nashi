// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_CustomDebugStringConvertible(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: CustomDebugStringConvertible>(_ type: T.Type) {}
        require(HTTPURLResponse.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
