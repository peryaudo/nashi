// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyAPNGDelayTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyAPNGDelayTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyAPNGDelayTime
    r.record("compiled", true)
}
