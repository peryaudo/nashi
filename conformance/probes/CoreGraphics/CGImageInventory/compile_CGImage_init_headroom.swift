// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_init_headroom(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, *) {
        let _: (Float, Int, Int, Int, Int, Int, CGColorSpace, CGBitmapInfo, CGDataProvider, UnsafePointer<CGFloat>?, Bool, CGColorRenderingIntent) -> CGImage? = {
            headroom, width, height, bpc, bpp, bpr, space, bitmapInfo, provider, decode, interpolate, intent in
            CGImage(headroom: headroom, width: width, height: height, bitsPerComponent: bpc,
                    bitsPerPixel: bpp, bytesPerRow: bpr, space: space, bitmapInfo: bitmapInfo,
                    provider: provider, decode: decode, shouldInterpolate: interpolate, intent: intent)
        }
    }
    r.record("compiles", true)
}
