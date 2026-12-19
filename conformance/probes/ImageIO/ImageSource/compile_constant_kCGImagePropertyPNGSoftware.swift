// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGSoftware.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGSoftware(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGSoftware
    r.record("compiled", true)
}
