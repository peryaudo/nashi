// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_mutation_2(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGPoint.zero
    value.x = CGFloat.infinity
    value.y = CGFloat.nan
    r.record("components", bits([value.x, value.y]))
    r.record("componentTypes", [String(reflecting: type(of: value.x)), String(reflecting: type(of: value.y))])
}
