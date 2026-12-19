// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyAPNGLoopCount.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyAPNGLoopCount(_ r: Recorder) {
    let _: CFString = kCGImagePropertyAPNGLoopCount
    r.record("compiled", true)
}
