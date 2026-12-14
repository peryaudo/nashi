// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_defaultPriority(_ r: Recorder) {
    func check() { let _: Float = URLSessionTask.defaultPriority }
    _ = check
    r.record("compiled", true)
}
