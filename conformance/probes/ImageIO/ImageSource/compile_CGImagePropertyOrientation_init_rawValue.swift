// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImagePropertyOrientation.init(rawValue:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImagePropertyOrientation_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CGImagePropertyOrientation? = CGImagePropertyOrientation.init(rawValue:)
    r.record("compiled", true)
}
