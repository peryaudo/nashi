// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyAPNGFrameInfoArray.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyAPNGFrameInfoArray(_ r: Recorder) {
    let _: CFString = kCGImagePropertyAPNGFrameInfoArray
    r.record("compiled", true)
}
