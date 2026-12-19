// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyOrientation.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyOrientation(_ r: Recorder) {
    let _: CFString = kCGImagePropertyOrientation
    r.record("compiled", true)
}
