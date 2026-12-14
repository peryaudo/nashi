// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_startLoading(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtocol) -> () -> Void = URLProtocol.startLoading
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
