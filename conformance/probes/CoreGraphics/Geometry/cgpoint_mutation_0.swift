// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_mutation_0(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGPoint.zero
    value.x = 1.5
    value.y = -3.25
    r.record("components", bits([value.x, value.y]))
    r.record("componentTypes", [String(reflecting: type(of: value.x)), String(reflecting: type(of: value.y))])
}
