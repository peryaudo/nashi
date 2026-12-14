// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_canInit_task(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLSessionTask) -> Bool = URLProtocol.canInit(with:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
