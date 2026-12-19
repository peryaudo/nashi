// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceShouldAllowFloat.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceShouldAllowFloat(_ r: Recorder) {
    let _: CFString = kCGImageSourceShouldAllowFloat
    r.record("compiled", true)
}
