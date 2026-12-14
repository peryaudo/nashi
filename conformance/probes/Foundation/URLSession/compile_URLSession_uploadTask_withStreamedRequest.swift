// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_uploadTask_withStreamedRequest(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest) {
        let _: URLSessionUploadTask = value.uploadTask(withStreamedRequest: request)
    }
    _ = check
    r.record("compiled", true)
}
