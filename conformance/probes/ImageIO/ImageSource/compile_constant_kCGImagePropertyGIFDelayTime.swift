// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFDelayTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFDelayTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFDelayTime
    r.record("compiled", true)
}
