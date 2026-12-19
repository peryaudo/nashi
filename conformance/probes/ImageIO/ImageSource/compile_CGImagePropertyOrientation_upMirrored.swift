// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.upMirrored.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_upMirrored(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .upMirrored
    r.record("compiled", true)
}
