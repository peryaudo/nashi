// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_init_data_bitmapInfo(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, Int, Int, Int, Int, CGColorSpace?, CGBitmapInfo) -> CGContext? = CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)
    r.record("compiles", true)
}
