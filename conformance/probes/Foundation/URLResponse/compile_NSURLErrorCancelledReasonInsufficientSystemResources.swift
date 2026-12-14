// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorCancelledReasonInsufficientSystemResources(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorCancelledReasonInsufficientSystemResources
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
