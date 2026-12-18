// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapBigDoubleToHost(_ r: Recorder) {
    let f: (NSSwappedDouble) -> Double = NSSwapBigDoubleToHost
    _ = f
    r.record("compiled", true)
}
