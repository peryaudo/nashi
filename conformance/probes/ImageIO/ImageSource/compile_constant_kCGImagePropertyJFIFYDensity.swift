// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyJFIFYDensity.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyJFIFYDensity(_ r: Recorder) {
    let _: CFString = kCGImagePropertyJFIFYDensity
    r.record("compiled", true)
}
