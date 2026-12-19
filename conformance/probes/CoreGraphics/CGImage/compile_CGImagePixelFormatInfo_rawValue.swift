// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_rawValue(_ r: Recorder) {
    let _: (CGImagePixelFormatInfo) -> UInt32 = { $0.rawValue }
    r.record("compiles", true)
}
