// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_task(_ r: Recorder) {
    func checkDeclaration() {
        func read(_ instance: URLProtocol) -> URLSessionTask? { instance.task }
        _ = read
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
