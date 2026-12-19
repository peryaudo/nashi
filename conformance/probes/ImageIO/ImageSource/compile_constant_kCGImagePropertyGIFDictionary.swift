// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFDictionary.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFDictionary(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFDictionary
    r.record("compiled", true)
}
