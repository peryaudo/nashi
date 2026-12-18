// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_oak_shelter(_ r: Recorder) {
    let value: CGRect = CGRect(x: 3.0, y: -4.0, width: 4, height: 5)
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
