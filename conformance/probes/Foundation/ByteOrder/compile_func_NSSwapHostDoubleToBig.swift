// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapHostDoubleToBig(_ r: Recorder) {
    let f: (Double) -> NSSwappedDouble = NSSwapHostDoubleToBig
    _ = f
    r.record("compiled", true)
}
