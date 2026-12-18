// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_quince_shelter(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value: CGRect = CGRect(x: 3.0, y: -4.0, width: 4, height: 5)
        r.record("text", value.formattedDescription)
    }
}
