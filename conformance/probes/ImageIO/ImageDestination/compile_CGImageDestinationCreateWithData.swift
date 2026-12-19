// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationCreateWithData(_ r: Recorder) {
    let _: (CFMutableData, CFString, Int, CFDictionary?) -> CGImageDestination? = CGImageDestinationCreateWithData
    r.record("compiled", true)
}
