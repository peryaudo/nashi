// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_2(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value: CGRect = CGRect(x: CGFloat.nan, y: CGFloat.infinity, width: 2, height: 1)
        r.record("text", value.formattedDescription)
    }
}
