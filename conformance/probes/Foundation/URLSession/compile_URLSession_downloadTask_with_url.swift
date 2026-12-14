// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_downloadTask_with_url(_ r: Recorder) {
    func check(_ value: URLSession, _ url: URL) {
        let _: URLSessionDownloadTask = value.downloadTask(with: url)
    }
    _ = check
    r.record("compiled", true)
}
