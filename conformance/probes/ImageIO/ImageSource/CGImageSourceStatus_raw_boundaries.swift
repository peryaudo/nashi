// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_CGImageSourceStatus_raw_boundaries(_ r: Recorder) {
    for raw: Int32 in [-100, 100, 0] {
        r.record(String(raw), CGImageSourceStatus(rawValue: raw)?.rawValue)
    }
}
