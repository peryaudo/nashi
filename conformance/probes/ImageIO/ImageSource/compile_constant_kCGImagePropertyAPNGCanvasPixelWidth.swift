// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyAPNGCanvasPixelWidth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyAPNGCanvasPixelWidth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyAPNGCanvasPixelWidth
    r.record("compiled", true)
}
