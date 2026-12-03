// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_setThreadPriority_other(_ r: Recorder) {
    let f: (Double) -> Bool = { Thread.setThreadPriority($0) }
    _ = f
    r.record("compiled", true)
}
