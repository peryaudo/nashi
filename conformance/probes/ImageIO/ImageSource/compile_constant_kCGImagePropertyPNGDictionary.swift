// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyPNGDictionary.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyPNGDictionary(_ r: Recorder) {
    let _: CFString = kCGImagePropertyPNGDictionary
    r.record("compiled", true)
}
