// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_isMultiThreaded(_ r: Recorder) {
    let f: () -> Bool = Thread.isMultiThreaded
    _ = f
    r.record("compiled", true)
}
