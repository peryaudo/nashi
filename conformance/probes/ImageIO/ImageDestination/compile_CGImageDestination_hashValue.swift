// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestination_hashValue(_ r: Recorder) {
    let _: (CGImageDestination) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
