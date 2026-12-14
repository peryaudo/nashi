// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionDownloadTask_cancel_byProducingResumeData(_ r: Recorder) {
    func check(_ value: URLSessionDownloadTask, _ completionHandler: @escaping @Sendable (Data?) -> Void) {
        value.cancel(byProducingResumeData: completionHandler)
    }
    _ = check
    r.record("compiled", true)
}
