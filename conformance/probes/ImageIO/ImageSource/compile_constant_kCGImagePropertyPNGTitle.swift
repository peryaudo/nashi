// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGTitle.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGTitle(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGTitle
    r.record("compiled", true)
}
