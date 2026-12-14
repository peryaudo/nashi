// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_delegate(_ r: Recorder) {
    func check(_ value: URLSessionTask, _ input: (any URLSessionTaskDelegate)?) {
        let _: (any URLSessionTaskDelegate)? = value.delegate
        value.delegate = input
    }
    _ = check
    r.record("compiled", true)
}
