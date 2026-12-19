// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_type_CGImagePropertyOrientation(_ r: Recorder) {
    let _: CGImagePropertyOrientation.Type = CGImagePropertyOrientation.self
    r.record("compiled", true)
}
