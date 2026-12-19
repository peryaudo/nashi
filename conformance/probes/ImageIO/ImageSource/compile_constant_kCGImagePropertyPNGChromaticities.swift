// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGChromaticities.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGChromaticities(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGChromaticities
    r.record("compiled", true)
}
