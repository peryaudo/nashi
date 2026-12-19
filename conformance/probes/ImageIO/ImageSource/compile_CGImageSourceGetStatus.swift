// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceGetStatus(_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceGetStatus(_ r: Recorder) {
    let _: (CGImageSource) -> CGImageSourceStatus = CGImageSourceGetStatus(_:)
    r.record("compiled", true)
}
