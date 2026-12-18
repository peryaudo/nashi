// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapLittleIntToHost(_ r: Recorder) {
    let f: (UInt32) -> UInt32 = NSSwapLittleIntToHost
    _ = f
    r.record("compiled", true)
}
