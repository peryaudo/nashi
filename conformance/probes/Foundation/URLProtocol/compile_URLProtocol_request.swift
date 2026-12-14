// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_request(_ r: Recorder) {
    func checkDeclaration() {
        func read(_ instance: URLProtocol) -> URLRequest { instance.request }
        _ = read
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
