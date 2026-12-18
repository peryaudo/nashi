// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapLittleFloatToHost(_ r: Recorder) {
    let f: (NSSwappedFloat) -> Float = NSSwapLittleFloatToHost
    _ = f
    r.record("compiled", true)
}
