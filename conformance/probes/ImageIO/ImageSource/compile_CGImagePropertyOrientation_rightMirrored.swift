// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.rightMirrored.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_rightMirrored(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .rightMirrored
    r.record("compiled", true)
}
