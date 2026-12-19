// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGAuthor.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGAuthor(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGAuthor
    r.record("compiled", true)
}
