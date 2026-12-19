// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGDisclaimer.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGDisclaimer(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGDisclaimer
    r.record("compiled", true)
}
