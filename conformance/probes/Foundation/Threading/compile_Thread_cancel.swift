// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_cancel(_ r: Recorder) {
    let f: (Thread) -> () -> Void = Thread.cancel
    _ = f
    r.record("compiled", true)
}
