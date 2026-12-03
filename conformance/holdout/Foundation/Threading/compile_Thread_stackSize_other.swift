// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_stackSize_other(_ r: Recorder) {
    let thread = Thread()
    thread.stackSize = 1048576
    let size: Int = thread.stackSize
    _ = size
    r.record("compiled", true)
}
