// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapLittleDoubleToHost(_ r: Recorder) {
    let f: (NSSwappedDouble) -> Double = NSSwapLittleDoubleToHost
    _ = f
    r.record("compiled", true)
}
