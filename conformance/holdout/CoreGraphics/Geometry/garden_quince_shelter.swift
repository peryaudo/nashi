// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_quince_shelter(_ r: Recorder) {
    let value: CGRect = CGRect(x: 3.0, y: -4.0, width: 4, height: 5)
    r.record("reflectiveText", String(reflecting: value))
}
