// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyTIFFResolutionUnit.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyTIFFResolutionUnit(_ r: Recorder) {
    let _: CFString = kCGImagePropertyTIFFResolutionUnit
    r.record("compiled", true)
}
