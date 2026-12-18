// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapHostLongLongToLittle(_ r: Recorder) {
    let f: (UInt64) -> UInt64 = NSSwapHostLongLongToLittle
    _ = f
    r.record("compiled", true)
}
