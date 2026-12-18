// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_classification_8(_ r: Recorder) {
    let value = CGRect(x: -CGFloat.infinity, y: 0, width: CGFloat.infinity, height: 1)
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
