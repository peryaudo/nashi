// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_priority(_ r: Recorder) {
    func check(_ value: URLSessionTask, _ input: Float) {
        let _: Float = value.priority
        value.priority = input
    }
    _ = check
    r.record("compiled", true)
}
