// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationAddImage(_ r: Recorder) {
    let _: (CGImageDestination, CGImage, CFDictionary?) -> Void = CGImageDestinationAddImage
    r.record("compiled", true)
}
