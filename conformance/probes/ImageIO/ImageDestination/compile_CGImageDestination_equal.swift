// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestination_equal(_ r: Recorder) {
    let _: (CGImageDestination, CGImageDestination) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
