// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGGamma.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGGamma(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGGamma
    r.record("compiled", true)
}
