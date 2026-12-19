// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceGetType(_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceGetType(_ r: Recorder) {
    let _: (CGImageSource) -> CFString? = CGImageSourceGetType(_:)
    r.record("compiled", true)
}
