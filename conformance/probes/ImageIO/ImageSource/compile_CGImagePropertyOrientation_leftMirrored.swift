// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.leftMirrored.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_leftMirrored(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .leftMirrored
    r.record("compiled", true)
}
