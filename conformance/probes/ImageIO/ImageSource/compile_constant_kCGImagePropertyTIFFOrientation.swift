// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyTIFFOrientation.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyTIFFOrientation(_ r: Recorder) {
    let _: CFString = kCGImagePropertyTIFFOrientation
    r.record("compiled", true)
}
