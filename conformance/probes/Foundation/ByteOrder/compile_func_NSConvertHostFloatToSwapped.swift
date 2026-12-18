// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSConvertHostFloatToSwapped(_ r: Recorder) {
    let f: (Float) -> NSSwappedFloat = NSConvertHostFloatToSwapped
    _ = f
    r.record("compiled", true)
}
