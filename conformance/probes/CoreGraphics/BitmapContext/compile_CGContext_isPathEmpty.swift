// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_isPathEmpty(_ r: Recorder) {
    let read: (CGContext) -> Bool = { value in value.isPathEmpty }
    _ = read
    r.record("compiles", true)
}
