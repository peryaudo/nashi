// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_constant_kCGImageDestinationLossyCompressionQuality(_ r: Recorder) {
    let _: CFString = kCGImageDestinationLossyCompressionQuality
    r.record("compiled", true)
}
