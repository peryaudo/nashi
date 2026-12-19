// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCreateIncremental(_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCreateIncremental(_ r: Recorder) {
    let _: (CFDictionary?) -> CGImageSource = CGImageSourceCreateIncremental(_:)
    r.record("compiled", true)
}
