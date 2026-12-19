// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CGImagePixelFormatInfo? = { a0 in CGImagePixelFormatInfo(rawValue: a0) }
    r.record("compiles", true)
}
