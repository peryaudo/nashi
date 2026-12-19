// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyImageIndex.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyImageIndex(_ r: Recorder) {
    let _: CFString = kCGImagePropertyImageIndex
    r.record("compiled", true)
}
