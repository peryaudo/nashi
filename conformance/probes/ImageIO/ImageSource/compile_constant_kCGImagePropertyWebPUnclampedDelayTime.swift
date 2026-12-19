// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWebPUnclampedDelayTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWebPUnclampedDelayTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWebPUnclampedDelayTime
    r.record("compiled", true)
}
