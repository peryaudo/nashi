// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyJFIFVersion.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyJFIFVersion(_ r: Recorder) {
    let _: CFString = kCGImagePropertyJFIFVersion
    r.record("compiled", true)
}
