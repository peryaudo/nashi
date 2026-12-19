// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_constant_kCGImageDestinationImageMaxPixelSize(_ r: Recorder) {
    let _: CFString = kCGImageDestinationImageMaxPixelSize
    r.record("compiled", true)
}
