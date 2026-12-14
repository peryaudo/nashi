// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_prefersIncrementalDelivery(_ r: Recorder) {
    func check(_ value: URLSessionTask, _ input: Bool) {
        let _: Bool = value.prefersIncrementalDelivery
        value.prefersIncrementalDelivery = input
    }
    _ = check
    r.record("compiled", true)
}
