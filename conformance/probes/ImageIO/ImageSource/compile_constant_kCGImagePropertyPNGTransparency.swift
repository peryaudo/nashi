// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGTransparency.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGTransparency(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGTransparency
    r.record("compiled", true)
}
