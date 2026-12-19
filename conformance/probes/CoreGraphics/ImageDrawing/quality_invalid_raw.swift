// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_invalid_raw(_ r: Recorder) {
    r.record("values", [-1, 5, 1000].map { CGInterpolationQuality(rawValue: Int32($0))?.rawValue })
}
