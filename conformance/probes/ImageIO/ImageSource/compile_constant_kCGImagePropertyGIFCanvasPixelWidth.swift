// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFCanvasPixelWidth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFCanvasPixelWidth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFCanvasPixelWidth
    r.record("compiled", true)
}
