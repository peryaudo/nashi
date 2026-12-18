// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_boundingBoxOfClipPath(_ r: Recorder) {
    let read: (CGContext) -> CGRect = { value in value.boundingBoxOfClipPath }
    _ = read
    r.record("compiles", true)
}
