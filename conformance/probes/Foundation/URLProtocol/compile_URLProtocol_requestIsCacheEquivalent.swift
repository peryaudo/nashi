// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_requestIsCacheEquivalent(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLRequest, URLRequest) -> Bool = URLProtocol.requestIsCacheEquivalent(_:to:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
