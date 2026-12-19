// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyExifPixelYDimension.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyExifPixelYDimension(_ r: Recorder) {
    let _: CFString = kCGImagePropertyExifPixelYDimension
    r.record("compiled", true)
}
