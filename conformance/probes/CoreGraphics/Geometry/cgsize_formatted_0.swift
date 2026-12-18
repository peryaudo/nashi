// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_formatted_0(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value = CGSize(width: 2, height: -3)
        r.record("text", value.formattedDescription)
    }
}
