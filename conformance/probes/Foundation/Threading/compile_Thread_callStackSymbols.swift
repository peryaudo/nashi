// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_callStackSymbols(_ r: Recorder) {
    let symbols: [String] = Thread.callStackSymbols
    _ = symbols
    r.record("compiled", true)
}
