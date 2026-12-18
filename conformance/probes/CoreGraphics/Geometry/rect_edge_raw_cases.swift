// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_edge_raw_cases(_ r: Recorder) {
    let edges: [CGRectEdge] = [.minXEdge, .minYEdge, .maxXEdge, .maxYEdge]
    r.record("raw", edges.map { $0.rawValue })
    r.record("roundTrip", edges.map { CGRectEdge(rawValue: $0.rawValue) == $0 })
    r.record("distinct", Set(edges).count)
}
