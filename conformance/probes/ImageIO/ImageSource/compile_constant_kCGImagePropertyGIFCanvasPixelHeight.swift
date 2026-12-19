// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFCanvasPixelHeight.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFCanvasPixelHeight(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFCanvasPixelHeight
    r.record("compiled", true)
}
