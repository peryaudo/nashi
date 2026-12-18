// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_formatted_1(_ r: Recorder) {
    let value = CGPoint(x: 1.23456789, y: -0.000012345)
    r.record("reflectiveText", String(reflecting: value))
}
