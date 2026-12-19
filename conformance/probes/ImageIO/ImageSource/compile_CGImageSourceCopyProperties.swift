// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCopyProperties(_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCopyProperties(_ r: Recorder) {
    let _: (CGImageSource, CFDictionary?) -> CFDictionary? = CGImageSourceCopyProperties(_:_:)
    r.record("compiled", true)
}
