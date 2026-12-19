// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyDPIHeight.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyDPIHeight(_ r: Recorder) {
    let _: CFString = kCGImagePropertyDPIHeight
    r.record("compiled", true)
}
