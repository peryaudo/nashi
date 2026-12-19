// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_init_mask(_ r: Recorder) {
    let _: (Int, Int, Int, Int, Int, CGDataProvider, UnsafePointer<CGFloat>?, Bool) -> CGImage? = { a0, a1, a2, a3, a4, a5, a6, a7 in CGImage(maskWidth: a0, height: a1, bitsPerComponent: a2, bitsPerPixel: a3, bytesPerRow: a4, provider: a5, decode: a6, shouldInterpolate: a7) }
    r.record("compiles", true)
}
