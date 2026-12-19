// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyTIFFDictionary.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyTIFFDictionary(_ r: Recorder) {
    let _: CFString = kCGImagePropertyTIFFDictionary
    r.record("compiled", true)
}
