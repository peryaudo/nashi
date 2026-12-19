// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyHeight.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyHeight(_ r: Recorder) {
    let _: CFString = kCGImagePropertyHeight
    r.record("compiled", true)
}
