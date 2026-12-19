// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_contains_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.1, width: 0.2, height: 0.2)
    r.record("result", value.contains(value))
}
