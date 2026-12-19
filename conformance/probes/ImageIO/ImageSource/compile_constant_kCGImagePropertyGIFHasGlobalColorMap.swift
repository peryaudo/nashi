// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFHasGlobalColorMap.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFHasGlobalColorMap(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFHasGlobalColorMap
    r.record("compiled", true)
}
