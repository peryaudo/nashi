// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPixelFormat.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPixelFormat(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPixelFormat
    r.record("compiled", true)
}
