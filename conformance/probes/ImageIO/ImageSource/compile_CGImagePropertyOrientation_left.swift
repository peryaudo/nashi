// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.left.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_left(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .left
    r.record("compiled", true)
}
