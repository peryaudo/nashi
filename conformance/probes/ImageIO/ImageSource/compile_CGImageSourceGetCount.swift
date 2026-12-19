// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceGetCount(_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceGetCount(_ r: Recorder) {
    let _: (CGImageSource) -> Int = CGImageSourceGetCount(_:)
    r.record("compiled", true)
}
