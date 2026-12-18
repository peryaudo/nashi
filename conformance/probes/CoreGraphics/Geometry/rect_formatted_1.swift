// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_1(_ r: Recorder) {
    let value: CGRect = CGRect(x: 1.23456789, y: -0.000123456, width: -3.5, height: 1e30)
    r.record("reflectiveText", String(reflecting: value))
}
