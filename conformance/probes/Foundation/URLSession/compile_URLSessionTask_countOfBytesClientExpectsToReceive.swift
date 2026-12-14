// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_countOfBytesClientExpectsToReceive(_ r: Recorder) {
    func check(_ value: URLSessionTask, _ input: Int64) {
        let _: Int64 = value.countOfBytesClientExpectsToReceive
        value.countOfBytesClientExpectsToReceive = input
    }
    _ = check
    r.record("compiled", true)
}
