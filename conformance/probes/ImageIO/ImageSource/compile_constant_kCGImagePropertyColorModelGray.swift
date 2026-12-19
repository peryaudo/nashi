// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyColorModelGray.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyColorModelGray(_ r: Recorder) {
    let _: CFString = kCGImagePropertyColorModelGray
    r.record("compiled", true)
}
