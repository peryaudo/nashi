// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_allHeaderFields(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<HTTPURLResponse, [AnyHashable : Any]> = \HTTPURLResponse.allHeaderFields
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
