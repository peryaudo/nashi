// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_classification_5(_ r: Recorder) {
    let value = CGRect(origin: CGRect.infinite.origin, size: CGRect.infinite.size)
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
