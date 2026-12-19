// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCopyPropertiesAtIndex(_:_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCopyPropertiesAtIndex(_ r: Recorder) {
    let _: (CGImageSource, Int, CFDictionary?) -> CFDictionary? = CGImageSourceCopyPropertiesAtIndex(_:_:_:)
    r.record("compiled", true)
}
