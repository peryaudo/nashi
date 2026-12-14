// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_type_URLProtocol(_ r: Recorder) {
    func checkDeclaration() {
        let _: NSObject.Type = URLProtocol.self
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
