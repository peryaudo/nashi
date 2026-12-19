// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWebPCanvasPixelHeight.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWebPCanvasPixelHeight(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWebPCanvasPixelHeight
    r.record("compiled", true)
}
