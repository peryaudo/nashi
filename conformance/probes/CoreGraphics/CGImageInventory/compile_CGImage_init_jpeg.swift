// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_init_jpeg(_ r: Recorder) {
    let _: (CGDataProvider, UnsafePointer<CGFloat>?, Bool, CGColorRenderingIntent) -> CGImage? = {
        CGImage(jpegDataProviderSource: $0, decode: $1, shouldInterpolate: $2, intent: $3)
    }
    r.record("compiles", true)
}
