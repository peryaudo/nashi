// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceTypeIdentifierHint.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceTypeIdentifierHint(_ r: Recorder) {
    let _: CFString = kCGImageSourceTypeIdentifierHint
    r.record("compiled", true)
}
