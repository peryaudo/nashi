// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_init_data_release_bitmapInfo(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, Int, Int, Int, Int, CGColorSpace?, CGBitmapInfo, CGBitmapContextReleaseDataCallback?, UnsafeMutableRawPointer?) -> CGContext? = CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:releaseCallback:releaseInfo:)
    r.record("compiles", true)
}
