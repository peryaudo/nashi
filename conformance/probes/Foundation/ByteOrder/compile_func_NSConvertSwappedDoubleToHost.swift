// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSConvertSwappedDoubleToHost(_ r: Recorder) {
    let f: (NSSwappedDouble) -> Double = NSConvertSwappedDoubleToHost
    _ = f
    r.record("compiled", true)
}
