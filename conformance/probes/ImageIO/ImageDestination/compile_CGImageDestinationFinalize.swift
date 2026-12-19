// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationFinalize(_ r: Recorder) {
    let _: (CGImageDestination) -> Bool = CGImageDestinationFinalize
    r.record("compiled", true)
}
