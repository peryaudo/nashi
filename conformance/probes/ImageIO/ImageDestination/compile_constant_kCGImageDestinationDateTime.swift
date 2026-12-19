// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_constant_kCGImageDestinationDateTime(_ r: Recorder) {
    let _: CFString = kCGImageDestinationDateTime
    r.record("compiled", true)
}
