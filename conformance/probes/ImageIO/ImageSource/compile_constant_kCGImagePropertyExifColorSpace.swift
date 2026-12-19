// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyExifColorSpace.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyExifColorSpace(_ r: Recorder) {
    let _: CFString = kCGImagePropertyExifColorSpace
    r.record("compiled", true)
}
