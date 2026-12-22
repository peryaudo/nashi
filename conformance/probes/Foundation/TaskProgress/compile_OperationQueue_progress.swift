// SPDX-License-Identifier: Apache-2.0
import Foundation
import Dispatch
import ProbeKit

func probe_Foundation_TaskProgress_compile_OperationQueue_progress(_ r: Recorder) {
    let get: (OperationQueue) -> Progress = { $0.progress }
    _ = get
    r.record("compiled", true)
}
