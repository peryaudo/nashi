// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSErrorFailingURLStringKey(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSErrorFailingURLStringKey
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
