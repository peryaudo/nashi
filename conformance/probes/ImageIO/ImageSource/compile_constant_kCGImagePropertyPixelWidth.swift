// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPixelWidth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPixelWidth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPixelWidth
    r.record("compiled", true)
}
