// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_getTasksWithCompletionHandler(_ r: Recorder) {
    func check(_ value: URLSession, _ completionHandler: @escaping @Sendable ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) -> Void) {
        value.getTasksWithCompletionHandler(completionHandler)
    }
    _ = check
    r.record("compiled", true)
}
