// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyAPNGUnclampedDelayTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyAPNGUnclampedDelayTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyAPNGUnclampedDelayTime
    r.record("compiled", true)
}
