// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_downloadTask_with_request_completionHandler(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest, _ completionHandler: @escaping @Sendable (URL?, URLResponse?, (any Error)?) -> Void) {
        let _: URLSessionDownloadTask = value.downloadTask(with: request, completionHandler: completionHandler)
    }
    _ = check
    r.record("compiled", true)
}
