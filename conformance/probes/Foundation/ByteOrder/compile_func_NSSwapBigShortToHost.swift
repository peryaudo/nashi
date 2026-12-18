// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapBigShortToHost(_ r: Recorder) {
    let f: (UInt16) -> UInt16 = NSSwapBigShortToHost
    _ = f
    r.record("compiled", true)
}
