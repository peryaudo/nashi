// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_CGImagePropertyOrientation_raw_boundaries(_ r: Recorder) {
    for raw: UInt32 in [0, 1, 8, 9] {
        r.record(String(raw), CGImagePropertyOrientation(rawValue: raw)?.rawValue)
    }
}
