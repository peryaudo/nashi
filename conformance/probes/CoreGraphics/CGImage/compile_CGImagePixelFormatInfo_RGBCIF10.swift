// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_RGBCIF10(_ r: Recorder) {
    let _: CGImagePixelFormatInfo = CGImagePixelFormatInfo.RGBCIF10
    r.record("compiles", true)
}
