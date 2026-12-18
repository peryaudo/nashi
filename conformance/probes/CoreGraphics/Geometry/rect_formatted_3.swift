// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_3(_ r: Recorder) {
    let value: CGRect = .null
    r.record("reflectiveText", String(reflecting: value))
}
