// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorBackgroundTaskCancelledReasonKey(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLErrorBackgroundTaskCancelledReasonKey
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
