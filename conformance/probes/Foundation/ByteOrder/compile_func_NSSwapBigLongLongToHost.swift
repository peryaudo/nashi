// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapBigLongLongToHost(_ r: Recorder) {
    let f: (UInt64) -> UInt64 = NSSwapBigLongLongToHost
    _ = f
    r.record("compiled", true)
}
