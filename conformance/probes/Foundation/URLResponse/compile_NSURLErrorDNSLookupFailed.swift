// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorDNSLookupFailed(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorDNSLookupFailed
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
