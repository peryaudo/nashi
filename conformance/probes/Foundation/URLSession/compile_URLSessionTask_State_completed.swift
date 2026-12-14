// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_State_completed(_ r: Recorder) {
    func check() { let _: URLSessionTask.State = .completed }
    _ = check
    r.record("compiled", true)
}
