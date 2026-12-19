// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyFileSize.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyFileSize(_ r: Recorder) {
    let _: CFString = kCGImagePropertyFileSize
    r.record("compiled", true)
}
