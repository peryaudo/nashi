// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_2(_ r: Recorder) {
    let value: CGRect = CGRect(x: CGFloat.nan, y: CGFloat.infinity, width: 2, height: 1)
    r.record("reflectiveText", String(reflecting: value))
}
