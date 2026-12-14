// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_supportsSecureCoding(_ r: Recorder) {
    func checkDeclaration() {
        let _: Bool = URLResponse.supportsSecureCoding
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
