// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyAPNGCanvasPixelHeight.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyAPNGCanvasPixelHeight(_ r: Recorder) {
    let _: CFString = kCGImagePropertyAPNGCanvasPixelHeight
    r.record("compiled", true)
}
