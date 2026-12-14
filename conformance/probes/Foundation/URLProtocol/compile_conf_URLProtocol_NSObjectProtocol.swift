// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_conf_URLProtocol_NSObjectProtocol(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: NSObjectProtocol>(_ type: T.Type) {}
        require(URLProtocol.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
