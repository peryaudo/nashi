// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorRequestBodyStreamExhausted(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorRequestBodyStreamExhausted
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
