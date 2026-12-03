// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_threadPriority_class(_ r: Recorder) {
    let f: () -> Double = Thread.threadPriority
    _ = f
    r.record("compiled", true)
}
