// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyColorModel.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyColorModel(_ r: Recorder) {
    let _: CFString = kCGImagePropertyColorModel
    r.record("compiled", true)
}
