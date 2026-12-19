// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_reflected_names(_ r: Recorder) {
    r.record("destination", String(reflecting: CGImageDestination.self))
    r.record("mutableData", String(reflecting: CFMutableData.self))
}
