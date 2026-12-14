// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_unregisterClass(_ r: Recorder) {
    func checkDeclaration() {
        let _: (AnyClass) -> Void = URLProtocol.unregisterClass(_:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
