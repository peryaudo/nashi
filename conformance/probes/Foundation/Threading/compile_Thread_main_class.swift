// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_main_class(_ r: Recorder) {
    let thread: Thread = Thread.main
    _ = thread
    r.record("compiled", true)
}
