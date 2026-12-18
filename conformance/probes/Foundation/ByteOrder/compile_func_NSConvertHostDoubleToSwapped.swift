// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSConvertHostDoubleToSwapped(_ r: Recorder) {
    let f: (Double) -> NSSwappedDouble = NSConvertHostDoubleToSwapped
    _ = f
    r.record("compiled", true)
}
