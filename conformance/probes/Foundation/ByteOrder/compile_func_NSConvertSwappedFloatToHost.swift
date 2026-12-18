// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSConvertSwappedFloatToHost(_ r: Recorder) {
    let f: (NSSwappedFloat) -> Float = NSConvertSwappedFloatToHost
    _ = f
    r.record("compiled", true)
}
