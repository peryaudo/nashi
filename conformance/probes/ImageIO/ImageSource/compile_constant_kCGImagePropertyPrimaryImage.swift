// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPrimaryImage.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPrimaryImage(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPrimaryImage
    r.record("compiled", true)
}
