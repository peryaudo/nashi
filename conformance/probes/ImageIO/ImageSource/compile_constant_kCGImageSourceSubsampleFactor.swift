// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceSubsampleFactor.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceSubsampleFactor(_ r: Recorder) {
    let _: CFString = kCGImageSourceSubsampleFactor
    r.record("compiled", true)
}
