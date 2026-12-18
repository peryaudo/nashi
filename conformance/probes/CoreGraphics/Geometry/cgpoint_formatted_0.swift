// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_formatted_0(_ r: Recorder) {
    let value = CGPoint(x: 2, y: -3)
    r.record("reflectiveText", String(reflecting: value))
}
