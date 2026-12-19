// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFLoopCount.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFLoopCount(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFLoopCount
    r.record("compiled", true)
}
