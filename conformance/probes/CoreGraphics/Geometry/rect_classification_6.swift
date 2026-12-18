// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_classification_6(_ r: Recorder) {
    let value = CGRect(origin: CGRect.infinite.origin, size: CGSize(width: CGRect.infinite.size.width.nextDown, height: CGRect.infinite.size.height))
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
