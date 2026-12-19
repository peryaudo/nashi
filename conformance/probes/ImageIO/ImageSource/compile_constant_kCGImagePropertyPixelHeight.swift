// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPixelHeight.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPixelHeight(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPixelHeight
    r.record("compiled", true)
}
