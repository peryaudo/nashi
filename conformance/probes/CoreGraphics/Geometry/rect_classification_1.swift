// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_classification_1(_ r: Recorder) {
    let value = CGRect(x: 1, y: CGFloat.infinity, width: 2, height: 3)
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
