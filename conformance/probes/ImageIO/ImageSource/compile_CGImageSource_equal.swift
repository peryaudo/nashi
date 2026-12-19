// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSource.==(_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSource_equal(_ r: Recorder) {
    let _: (CGImageSource, CGImageSource) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
