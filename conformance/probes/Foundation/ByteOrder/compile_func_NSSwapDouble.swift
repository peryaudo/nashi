// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapDouble(_ r: Recorder) {
    let f: (NSSwappedDouble) -> NSSwappedDouble = NSSwapDouble
    _ = f
    r.record("compiled", true)
}
