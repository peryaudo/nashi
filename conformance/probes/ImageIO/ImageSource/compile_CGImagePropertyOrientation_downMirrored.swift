// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.downMirrored.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_downMirrored(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .downMirrored
    r.record("compiled", true)
}
