// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_originalRequest(_ r: Recorder) {
    func check(_ value: URLSessionTask) { let _: URLRequest? = value.originalRequest }
    _ = check
    r.record("compiled", true)
}
