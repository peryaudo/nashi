// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_currentRequest(_ r: Recorder) {
    func check(_ value: URLSessionTask) { let _: URLRequest? = value.currentRequest }
    _ = check
    r.record("compiled", true)
}
