// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_statusCode(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<HTTPURLResponse, Int> = \HTTPURLResponse.statusCode
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
