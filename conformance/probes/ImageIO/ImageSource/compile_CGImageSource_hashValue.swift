// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSource.hashValue.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSource_hashValue(_ r: Recorder) {
    let _: (CGImageSource) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
