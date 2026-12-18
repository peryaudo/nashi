// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_text_1(_ r: Recorder) {
    let value = CGSize(width: 1.23456789, height: -0.000012345)
    r.record("debug", value.debugDescription)
    r.record("description", String(describing: value))
    r.record("interpolation", "\(value)")
    var printed = ""
    print(value, to: &printed)
    r.record("printed", printed)
    var dumped = ""
    dump(value, to: &dumped)
    r.record("dumped", dumped)
}
