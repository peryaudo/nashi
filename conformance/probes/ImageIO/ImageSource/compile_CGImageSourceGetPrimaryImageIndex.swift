// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceGetPrimaryImageIndex(_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceGetPrimaryImageIndex(_ r: Recorder) {
    let _: (CGImageSource) -> Int = CGImageSourceGetPrimaryImageIndex(_:)
    r.record("compiled", true)
}
