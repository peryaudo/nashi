// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestination_hash(_ r: Recorder) {
    let _: (CGImageDestination, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
