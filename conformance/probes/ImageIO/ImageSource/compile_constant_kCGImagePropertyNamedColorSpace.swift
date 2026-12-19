// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyNamedColorSpace.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyNamedColorSpace(_ r: Recorder) {
    let _: CFString = kCGImagePropertyNamedColorSpace
    r.record("compiled", true)
}
