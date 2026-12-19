// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyBytesPerRow.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyBytesPerRow(_ r: Recorder) {
    let _: CFString = kCGImagePropertyBytesPerRow
    r.record("compiled", true)
}
