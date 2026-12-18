// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_formatted_4(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value: CGRect = .infinite
        r.record("text", value.formattedDescription)
    }
}
