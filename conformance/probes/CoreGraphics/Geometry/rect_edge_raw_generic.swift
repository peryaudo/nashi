// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_edge_raw_generic(_ r: Recorder) {
    func construct<T: RawRepresentable>(_ type: T.Type, rawValue: T.RawValue) -> T? {
        T(rawValue: rawValue)
    }

    let values: [UInt32] = [0, 4, UInt32.max]
    let results = values.map { construct(CGRectEdge.self, rawValue: $0) }
    r.record("isNil", results.map { $0 == nil })
    r.record("rawValues", results.map { $0.map { String($0.rawValue) } ?? "nil" })
}
