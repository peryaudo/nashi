// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyExifPixelXDimension.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyExifPixelXDimension(_ r: Recorder) {
    let _: CFString = kCGImagePropertyExifPixelXDimension
    r.record("compiled", true)
}
