// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_current(_ r: Recorder) {
    let thread: Thread = Thread.current
    _ = thread
    r.record("compiled", true)
}
