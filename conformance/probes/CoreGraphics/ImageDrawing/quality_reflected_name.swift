// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_quality_reflected_name(_ r: Recorder) {
    r.record("name", String(reflecting: CGInterpolationQuality.self))
}
