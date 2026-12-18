// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_edge_raw_invalid(_ r: Recorder) {
    let values: [UInt32] = [4, 5, UInt32.max]
    r.record("answers", values.map { CGRectEdge(rawValue: $0).map { String($0.rawValue) } ?? "nil" })
}
