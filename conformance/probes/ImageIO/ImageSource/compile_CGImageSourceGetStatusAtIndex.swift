// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceGetStatusAtIndex(_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceGetStatusAtIndex(_ r: Recorder) {
    let _: (CGImageSource, Int) -> CGImageSourceStatus = CGImageSourceGetStatusAtIndex(_:_:)
    r.record("compiled", true)
}
