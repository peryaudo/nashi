// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapBigLongToHost(_ r: Recorder) {
    let f: (UInt) -> UInt = NSSwapBigLongToHost
    _ = f
    r.record("compiled", true)
}
