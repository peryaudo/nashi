// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_lowPriority(_ r: Recorder) {
    func check() { let _: Float = URLSessionTask.lowPriority }
    _ = check
    r.record("compiled", true)
}
