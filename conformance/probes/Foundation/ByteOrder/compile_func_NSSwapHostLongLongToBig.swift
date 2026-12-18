// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapHostLongLongToBig(_ r: Recorder) {
    let f: (UInt64) -> UInt64 = NSSwapHostLongLongToBig
    _ = f
    r.record("compiled", true)
}
