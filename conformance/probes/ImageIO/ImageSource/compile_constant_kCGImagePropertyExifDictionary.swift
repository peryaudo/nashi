// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyExifDictionary.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyExifDictionary(_ r: Recorder) {
    let _: CFString = kCGImagePropertyExifDictionary
    r.record("compiled", true)
}
