// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_init_alpha_component_byteOrder_pixelFormat(_ r: Recorder) {
    let _: (CGImageAlphaInfo, CGImageComponentInfo, CGImageByteOrderInfo, CGImagePixelFormatInfo) -> CGBitmapInfo = {
        CGBitmapInfo(alpha: $0, component: $1, byteOrder: $2, pixelFormat: $3)
    }
    let _: (CGImagePixelFormatInfo) -> CGBitmapInfo = { CGBitmapInfo(pixelFormat: $0) }
    r.record("compiles", true)
}
