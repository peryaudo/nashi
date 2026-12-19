// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFTypeID.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_typealias_CFTypeID(_ r: Recorder) {
    let _: CFTypeID = UInt(0)
    r.record("compiled", true)
}
