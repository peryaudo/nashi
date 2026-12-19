// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGWarning.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGWarning(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGWarning
    r.record("compiled", true)
}
