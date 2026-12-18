// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapHostFloatToLittle(_ r: Recorder) {
    let f: (Float) -> NSSwappedFloat = NSSwapHostFloatToLittle
    _ = f
    r.record("compiled", true)
}
