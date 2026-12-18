// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_mutation_0(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGSize.zero
    value.width = 1.5
    value.height = -3.25
    r.record("components", bits([value.width, value.height]))
    r.record("componentTypes", [String(reflecting: type(of: value.width)), String(reflecting: type(of: value.height))])
}
