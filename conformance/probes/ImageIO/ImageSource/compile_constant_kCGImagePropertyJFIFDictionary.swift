// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyJFIFDictionary.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyJFIFDictionary(_ r: Recorder) {
    let _: CFString = kCGImagePropertyJFIFDictionary
    r.record("compiled", true)
}
