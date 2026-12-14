// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_resume(_ r: Recorder) {
    func check(_ value: URLSessionTask) {
        value.resume()
    }
    _ = check
    r.record("compiled", true)
}
