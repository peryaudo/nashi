// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_tasks(_ r: Recorder) {
    func check(_ value: URLSession) async { let _: ([URLSessionDataTask], [URLSessionUploadTask], [URLSessionDownloadTask]) = await value.tasks }
    _ = check
    r.record("compiled", true)
}
