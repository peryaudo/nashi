// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGDescription.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGDescription(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGDescription
    r.record("compiled", true)
}
