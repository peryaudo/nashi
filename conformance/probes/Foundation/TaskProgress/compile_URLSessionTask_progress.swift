// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

func probe_Foundation_TaskProgress_compile_URLSessionTask_progress(_ r: Recorder) {
    let get: (URLSessionTask) -> Progress = { $0.progress }
    _ = get
    r.record("compiled", true)
}
