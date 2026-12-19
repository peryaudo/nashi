// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.up.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_up(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .up
    r.record("compiled", true)
}
