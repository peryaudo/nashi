// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_formatted_1(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let value = CGSize(width: 1.23456789, height: -0.000012345)
        r.record("text", value.formattedDescription)
    }
}
