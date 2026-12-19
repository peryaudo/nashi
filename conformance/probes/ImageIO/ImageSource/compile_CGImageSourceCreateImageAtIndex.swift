// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCreateImageAtIndex(_:_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCreateImageAtIndex(_ r: Recorder) {
    let _: (CGImageSource, Int, CFDictionary?) -> CGImage? = CGImageSourceCreateImageAtIndex(_:_:_:)
    r.record("compiled", true)
}
