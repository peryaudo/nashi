// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_CustomStringConvertible(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: CustomStringConvertible>(_: T.Type) {}
        require(CachedURLResponse.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
