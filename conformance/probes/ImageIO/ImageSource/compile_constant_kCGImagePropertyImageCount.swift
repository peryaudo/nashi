// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyImageCount.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyImageCount(_ r: Recorder) {
    let _: CFString = kCGImagePropertyImageCount
    r.record("compiled", true)
}
