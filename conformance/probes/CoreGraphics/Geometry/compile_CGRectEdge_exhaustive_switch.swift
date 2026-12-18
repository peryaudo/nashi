// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRectEdge_exhaustive_switch(_ r: Recorder) {
    func classify(_ edge: CGRectEdge) -> Int {
        switch edge {
        case .minXEdge: return 0
        case .minYEdge: return 1
        case .maxXEdge: return 2
        case .maxYEdge: return 3
        }
    }
    let edges: [CGRectEdge] = [.minXEdge, .minYEdge, .maxXEdge, .maxYEdge]
    r.record("cases", edges.map(classify))
}
