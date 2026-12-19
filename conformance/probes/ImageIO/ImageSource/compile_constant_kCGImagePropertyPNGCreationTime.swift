// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGCreationTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGCreationTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGCreationTime
    r.record("compiled", true)
}
