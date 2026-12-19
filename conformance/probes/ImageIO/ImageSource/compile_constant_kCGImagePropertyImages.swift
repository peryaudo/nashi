// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyImages.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyImages(_ r: Recorder) {
    let _: CFString = kCGImagePropertyImages
    r.record("compiled", true)
}
