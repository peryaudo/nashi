// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyTIFFXResolution.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyTIFFXResolution(_ r: Recorder) {
    let _: CFString = kCGImagePropertyTIFFXResolution
    r.record("compiled", true)
}
