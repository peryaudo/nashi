// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_amber_meadow_footpath(_ r: Recorder) {
    r.record("values", [-2, 6, 999].map { CGInterpolationQuality(rawValue: Int32($0))?.rawValue })
}
