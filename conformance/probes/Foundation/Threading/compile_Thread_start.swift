// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_start(_ r: Recorder) {
    let f: (Thread) -> () -> Void = Thread.start
    _ = f
    r.record("compiled", true)
}
