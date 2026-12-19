// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_init_provider(_ r: Recorder) {
    let _: (Int, Int, Int, Int, Int, CGColorSpace, CGBitmapInfo, CGDataProvider, UnsafePointer<CGFloat>?, Bool, CGColorRenderingIntent) -> CGImage? = { a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10 in CGImage(width: a0, height: a1, bitsPerComponent: a2, bitsPerPixel: a3, bytesPerRow: a4, space: a5, bitmapInfo: a6, provider: a7, decode: a8, shouldInterpolate: a9, intent: a10) }
    r.record("compiles", true)
}
