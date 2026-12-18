// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_formatted_2(_ r: Recorder) {
    let value = CGPoint(x: CGFloat.infinity, y: CGFloat.nan)
    r.record("reflectiveText", String(reflecting: value))
}
