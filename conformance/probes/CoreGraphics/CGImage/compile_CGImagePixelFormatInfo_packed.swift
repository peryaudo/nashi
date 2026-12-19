// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_packed(_ r: Recorder) {
    let _: CGImagePixelFormatInfo = CGImagePixelFormatInfo.packed
    r.record("compiles", true)
}
