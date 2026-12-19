// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_type_CFMutableData(_ r: Recorder) {
    let _: CFMutableData.Type = CFMutableData.self
    r.record("compiled", true)
}
