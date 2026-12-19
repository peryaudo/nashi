// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGYPixelsPerMeter.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGYPixelsPerMeter(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGYPixelsPerMeter
    r.record("compiled", true)
}
