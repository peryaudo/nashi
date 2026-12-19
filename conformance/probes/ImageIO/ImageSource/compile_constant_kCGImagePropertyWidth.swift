// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWidth.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWidth(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWidth
    r.record("compiled", true)
}
