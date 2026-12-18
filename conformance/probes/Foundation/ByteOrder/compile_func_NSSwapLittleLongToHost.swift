// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapLittleLongToHost(_ r: Recorder) {
    let f: (UInt) -> UInt = NSSwapLittleLongToHost
    _ = f
    r.record("compiled", true)
}
