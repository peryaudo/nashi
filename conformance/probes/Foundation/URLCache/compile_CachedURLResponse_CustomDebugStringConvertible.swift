// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_CustomDebugStringConvertible(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: CustomDebugStringConvertible>(_: T.Type) {}
        require(CachedURLResponse.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
