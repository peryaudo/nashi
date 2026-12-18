// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_mutation_2(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGVector.zero
    value.dx = CGFloat.infinity
    value.dy = CGFloat.nan
    r.record("components", bits([value.dx, value.dy]))
    r.record("componentTypes", [String(reflecting: type(of: value.dx)), String(reflecting: type(of: value.dy))])
}
