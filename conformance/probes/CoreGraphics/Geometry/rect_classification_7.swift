// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_classification_7(_ r: Recorder) {
    let value = CGRect(x: CGRect.infinite.maxX, y: CGRect.infinite.maxY, width: -CGRect.infinite.width, height: -CGRect.infinite.height)
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
