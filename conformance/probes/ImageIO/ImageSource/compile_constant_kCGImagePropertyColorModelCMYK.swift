// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyColorModelCMYK.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyColorModelCMYK(_ r: Recorder) {
    let _: CFString = kCGImagePropertyColorModelCMYK
    r.record("compiled", true)
}
