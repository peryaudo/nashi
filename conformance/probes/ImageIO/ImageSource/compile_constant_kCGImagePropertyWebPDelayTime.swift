// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWebPDelayTime.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWebPDelayTime(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWebPDelayTime
    r.record("compiled", true)
}
