// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_setProperty_forKey_in(_ r: Recorder) {
    func checkDeclaration() {
        let _: (Any, String, NSMutableURLRequest) -> Void = URLProtocol.setProperty(_:forKey:in:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
