// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.right.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_right(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .right
    r.record("compiled", true)
}
