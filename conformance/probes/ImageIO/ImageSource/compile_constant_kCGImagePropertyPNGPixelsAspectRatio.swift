// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGPixelsAspectRatio.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGPixelsAspectRatio(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGPixelsAspectRatio
    r.record("compiled", true)
}
