// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_uploadTask_with_fromFile(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest, _ fileURL: URL) {
        let _: URLSessionUploadTask = value.uploadTask(with: request, fromFile: fileURL)
    }
    _ = check
    r.record("compiled", true)
}
