// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGXPixelsPerMeter.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGXPixelsPerMeter(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGXPixelsPerMeter
    r.record("compiled", true)
}
