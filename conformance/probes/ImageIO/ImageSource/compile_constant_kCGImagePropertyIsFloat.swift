// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyIsFloat.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyIsFloat(_ r: Recorder) {
    let _: CFString = kCGImagePropertyIsFloat
    r.record("compiled", true)
}
