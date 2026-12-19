// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_type_CGImageDestination(_ r: Recorder) {
    let _: CGImageDestination.Type = CGImageDestination.self
    r.record("compiled", true)
}
