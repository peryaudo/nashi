// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationGetTypeID(_ r: Recorder) {
    let _: () -> CFTypeID = CGImageDestinationGetTypeID
    r.record("compiled", true)
}
