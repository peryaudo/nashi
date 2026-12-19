// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationSetProperties(_ r: Recorder) {
    let _: (CGImageDestination, CFDictionary?) -> Void = CGImageDestinationSetProperties
    r.record("compiled", true)
}
