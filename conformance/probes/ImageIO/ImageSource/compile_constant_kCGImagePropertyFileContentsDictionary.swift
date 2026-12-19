// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyFileContentsDictionary.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyFileContentsDictionary(_ r: Recorder) {
    let _: CFString = kCGImagePropertyFileContentsDictionary
    r.record("compiled", true)
}
