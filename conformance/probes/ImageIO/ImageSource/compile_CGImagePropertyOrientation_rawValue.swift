// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.rawValue.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_rawValue(_ r: Recorder) {
    let _: (CGImagePropertyOrientation) -> UInt32 = { $0.rawValue }
    r.record("compiled", true)
}
