// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFUnclampedDelayTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFUnclampedDelayTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFUnclampedDelayTime
    r.record("compiled", true)
}
