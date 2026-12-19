// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyProfileName.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyProfileName(_ r: Recorder) {
    let _: CFString = kCGImagePropertyProfileName
    r.record("compiled", true)
}
