// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationCreateWithURL(_ r: Recorder) {
    let _: (CFURL, CFString, Int, CFDictionary?) -> CGImageDestination? = CGImageDestinationCreateWithURL
    r.record("compiled", true)
}
