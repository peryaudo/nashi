// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_timeoutIntervalForResource(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: TimeInterval) {
        let _: TimeInterval = value.timeoutIntervalForResource
        value.timeoutIntervalForResource = input
    }
    _ = check
    r.record("compiled", true)
}
