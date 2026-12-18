// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_text_0(_ r: Recorder) {
    let value: CGRect = CGRect(x: 2, y: -3, width: 4, height: 5)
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
