// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_dataTask_with_request(_ r: Recorder) {
    func check(_ value: URLSession, _ request: URLRequest) {
        let _: URLSessionDataTask = value.dataTask(with: request)
    }
    _ = check
    r.record("compiled", true)
}
