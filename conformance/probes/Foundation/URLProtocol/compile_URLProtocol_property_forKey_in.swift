// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_property_forKey_in(_ r: Recorder) {
    func checkDeclaration() {
        let _: (String, URLRequest) -> Any? = URLProtocol.property(forKey:in:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
