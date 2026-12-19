// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyColorModelRGB.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyColorModelRGB(_ r: Recorder) {
    let _: CFString = kCGImagePropertyColorModelRGB
    r.record("compiled", true)
}
