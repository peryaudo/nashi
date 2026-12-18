// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapLong(_ r: Recorder) {
    let f: (UInt) -> UInt = NSSwapLong
    _ = f
    r.record("compiled", true)
}
