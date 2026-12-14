// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionTask_State(_ r: Recorder) {
    let _: URLSessionTask.State.Type = URLSessionTask.State.self
    r.record("compiled", true)
}
