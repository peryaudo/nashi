// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSHostByteOrder(_ r: Recorder) {
    let f: () -> Int = NSHostByteOrder
    _ = f
    r.record("compiled", true)
}
