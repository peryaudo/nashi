// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_x_contains_rect(_ r: Recorder) {
    let value = CGRect(x: CGFloat.infinity, y: 1, width: 2, height: 3)
    let other = CGRect(x: 2, y: 3, width: 4, height: 5)
    r.record("answers", [value.contains(other), other.contains(value), value.contains(CGRect.null), value.contains(value), CGRect.infinite.contains(value)])
}
