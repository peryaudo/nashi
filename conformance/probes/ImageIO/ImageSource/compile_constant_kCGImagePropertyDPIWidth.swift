// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyDPIWidth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyDPIWidth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyDPIWidth
    r.record("compiled", true)
}
