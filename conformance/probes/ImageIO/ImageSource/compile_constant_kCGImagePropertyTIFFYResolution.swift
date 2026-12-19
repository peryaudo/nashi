// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyTIFFYResolution.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyTIFFYResolution(_ r: Recorder) {
    let _: CFString = kCGImagePropertyTIFFYResolution
    r.record("compiled", true)
}
