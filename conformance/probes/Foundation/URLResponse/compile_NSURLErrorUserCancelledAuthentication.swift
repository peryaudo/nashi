// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorUserCancelledAuthentication(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorUserCancelledAuthentication
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
