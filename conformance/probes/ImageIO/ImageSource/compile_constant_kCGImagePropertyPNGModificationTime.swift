// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGModificationTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGModificationTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGModificationTime
    r.record("compiled", true)
}
