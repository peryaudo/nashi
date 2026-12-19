// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyHasAlpha.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyHasAlpha(_ r: Recorder) {
    let _: CFString = kCGImagePropertyHasAlpha
    r.record("compiled", true)
}
