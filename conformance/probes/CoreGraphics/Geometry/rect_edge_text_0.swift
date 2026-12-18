// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_edge_text_0(_ r: Recorder) {
    let value: CGRectEdge = .minXEdge
    r.record("description", String(describing: value))
    r.record("reflection", String(reflecting: value))
    r.record("interpolation", "\(value)")
    var dumped = ""
    dump(value, to: &dumped)
    r.record("dumped", dumped)
}
