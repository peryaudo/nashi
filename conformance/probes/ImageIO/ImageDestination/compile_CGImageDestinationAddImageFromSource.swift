// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationAddImageFromSource(_ r: Recorder) {
    let _: (CGImageDestination, CGImageSource, Int, CFDictionary?) -> Void = CGImageDestinationAddImageFromSource
    r.record("compiled", true)
}
