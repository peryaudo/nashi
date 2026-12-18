// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_formatted_2(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value = CGPoint(x: CGFloat.infinity, y: CGFloat.nan)
        r.record("text", value.formattedDescription)
    }
}
