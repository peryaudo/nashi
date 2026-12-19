// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyJFIFXDensity.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyJFIFXDensity(_ r: Recorder) {
    let _: CFString = kCGImagePropertyJFIFXDensity
    r.record("compiled", true)
}
