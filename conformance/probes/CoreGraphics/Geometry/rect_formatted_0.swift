// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_0(_ r: Recorder) {
    let value: CGRect = CGRect(x: 2, y: -3, width: 4, height: 5)
    r.record("reflectiveText", String(reflecting: value))
}
