// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_rowan_shelter(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value: CGRect = CGRect(x: 2.23456789, y: -1.000123456, width: -3.5, height: 1e30)
        r.record("text", value.formattedDescription)
    }
}
