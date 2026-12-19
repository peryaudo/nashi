// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_RGB101010(_ r: Recorder) {
    let _: CGImagePixelFormatInfo = CGImagePixelFormatInfo.RGB101010
    r.record("compiles", true)
}
