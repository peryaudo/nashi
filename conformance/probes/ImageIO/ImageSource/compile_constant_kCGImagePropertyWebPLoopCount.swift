// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWebPLoopCount.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWebPLoopCount(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWebPLoopCount
    r.record("compiled", true)
}
