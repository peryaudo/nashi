// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGsRGBIntent.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGsRGBIntent(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGsRGBIntent
    r.record("compiled", true)
}
