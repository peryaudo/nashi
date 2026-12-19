// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCreateThumbnailAtIndex(_:_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCreateThumbnailAtIndex(_ r: Recorder) {
    let _: (CGImageSource, Int, CFDictionary?) -> CGImage? = CGImageSourceCreateThumbnailAtIndex(_:_:_:)
    r.record("compiled", true)
}
