// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyJFIFDensityUnit.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyJFIFDensityUnit(_ r: Recorder) {
    let _: CFString = kCGImagePropertyJFIFDensityUnit
    r.record("compiled", true)
}
