// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_pixelFormatInfo(_ r: Recorder) {
    let _: (CGImage) -> CGImagePixelFormatInfo = { $0.pixelFormatInfo }
    r.record("compiles", true)
}
