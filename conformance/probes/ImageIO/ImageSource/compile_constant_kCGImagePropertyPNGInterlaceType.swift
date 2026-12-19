// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGInterlaceType.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGInterlaceType(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGInterlaceType
    r.record("compiled", true)
}
