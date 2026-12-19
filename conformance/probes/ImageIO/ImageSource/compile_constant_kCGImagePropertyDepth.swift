// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyDepth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyDepth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyDepth
    r.record("compiled", true)
}
