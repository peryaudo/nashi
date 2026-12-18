// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_func_NSSwapFloat(_ r: Recorder) {
    let f: (NSSwappedFloat) -> NSSwappedFloat = NSSwapFloat
    _ = f
    r.record("compiled", true)
}
