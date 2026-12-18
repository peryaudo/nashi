// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_y_intersects(_ r: Recorder) {
    let value = CGRect(x: 1, y: CGFloat.infinity, width: 2, height: 3)
    let other = CGRect(x: 2, y: 3, width: 4, height: 5)
    r.record("answers", [value.intersects(other), other.intersects(value), value.intersects(.null), value.intersects(.infinite)])
}
