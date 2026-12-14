// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_downloadTask_with_request(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest) {
        let _: URLSessionDownloadTask = value.downloadTask(with: request)
    }
    _ = check
    r.record("compiled", true)
}
