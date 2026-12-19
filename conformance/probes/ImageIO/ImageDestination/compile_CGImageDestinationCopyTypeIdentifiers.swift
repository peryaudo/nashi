// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_CGImageDestinationCopyTypeIdentifiers(_ r: Recorder) {
    let _: () -> CFArray = CGImageDestinationCopyTypeIdentifiers
    r.record("compiled", true)
}
