// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_0(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value: CGRect = CGRect(x: 2, y: -3, width: 4, height: 5)
        r.record("text", value.formattedDescription)
    }
}
