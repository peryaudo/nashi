// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.down.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_down(_ r: Recorder) {
    let _: CGImagePropertyOrientation = .down
    r.record("compiled", true)
}
