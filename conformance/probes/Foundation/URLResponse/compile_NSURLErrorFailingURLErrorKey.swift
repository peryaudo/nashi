// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorFailingURLErrorKey(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLErrorFailingURLErrorKey
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
