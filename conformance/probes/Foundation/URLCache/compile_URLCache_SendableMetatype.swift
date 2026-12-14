// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_SendableMetatype(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: SendableMetatype>(_: T.Type) {}
        require(URLCache.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
