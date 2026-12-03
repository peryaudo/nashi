// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_callStackSymbols_other(_ r: Recorder) {
    let f: () -> [String] = { Thread.callStackSymbols }
    _ = f
    r.record("compiled", true)
}
