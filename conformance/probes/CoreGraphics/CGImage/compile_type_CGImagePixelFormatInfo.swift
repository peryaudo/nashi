// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_type_CGImagePixelFormatInfo(_ r: Recorder) {
    let _: CGImagePixelFormatInfo.Type = CGImagePixelFormatInfo.self
    r.record("compiles", true)
}
