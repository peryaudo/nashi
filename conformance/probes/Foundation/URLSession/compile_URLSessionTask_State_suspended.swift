// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_State_suspended(_ r: Recorder) {
    func check() { let _: URLSessionTask.State = .suspended }
    _ = check
    r.record("compiled", true)
}
