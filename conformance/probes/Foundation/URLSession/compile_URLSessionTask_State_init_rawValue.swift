// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_State_init_rawValue(_ r: Recorder) {
    func check(_ rawValue: Int) {
        let _: URLSessionTask.State? = URLSessionTask.State(rawValue: rawValue)
    }
    _ = check
    r.record("compiled", true)
}
