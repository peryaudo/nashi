// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFImageColorMap.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFImageColorMap(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFImageColorMap
    r.record("compiled", true)
}
