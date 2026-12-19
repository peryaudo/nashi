// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCreateWithData(_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCreateWithData(_ r: Recorder) {
    let _: (CFData, CFDictionary?) -> CGImageSource? = CGImageSourceCreateWithData(_:_:)
    r.record("compiled", true)
}
