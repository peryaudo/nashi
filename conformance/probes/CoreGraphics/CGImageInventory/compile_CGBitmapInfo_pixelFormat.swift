// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_pixelFormat(_ r: Recorder) {
    let _: WritableKeyPath<CGBitmapInfo, CGImagePixelFormatInfo> = \CGBitmapInfo.pixelFormat
    r.record("compiles", true)
}
