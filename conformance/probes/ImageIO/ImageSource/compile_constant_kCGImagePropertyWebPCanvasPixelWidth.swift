// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWebPCanvasPixelWidth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWebPCanvasPixelWidth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWebPCanvasPixelWidth
    r.record("compiled", true)
}
