// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_classification_2(_ r: Recorder) {
    let value = CGRect(x: -CGFloat.infinity, y: 0, width: 0, height: 0)
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
