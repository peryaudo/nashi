// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func bits(_ t: CATransform3D) -> [String] {
    let entries = [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                   t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44]
    return entries.map {
        let value = Double($0)
        return value.isNaN ? "nan" : String(value.bitPattern, radix: 16)
    }
}

func probe_QuartzCore_CATransform3D_rotation_snapping_ulp_boundary(_ r: Recorder) {
    let edge = CGFloat(Float.ulpOfOne)
    let offsets: [CGFloat] = [1e-7, edge.nextDown, edge, edge.nextUp,
                              CGFloat(Float.ulpOfOne.nextDown), CGFloat(Float.ulpOfOne.nextUp),
                              1.25e-7, 1.5e-7, 2e-7, 3e-7, 5e-7, 7.5e-7, 1e-6]
    let centers: [CGFloat] = [0, .pi / 2, .pi]
    for (centerIndex, center) in centers.enumerated() {
        for (index, offset) in offsets.enumerated() {
            for (side, angle) in [center - offset, center + offset].enumerated() {
                r.record("coordinate_\(centerIndex)_\(index)_\(side)",
                         bits(CATransform3DMakeRotation(angle, 0, 0, 1)))
                r.record("mixed_\(centerIndex)_\(index)_\(side)",
                         bits(CATransform3DMakeRotation(angle, 1, 1, 0)))
            }
        }
    }
    // Adding a one-ULP change of offset to a cardinal angle can round it away.
    for (centerIndex, center) in centers.dropFirst().enumerated() {
        for (side, angle) in [center - edge, center + edge].enumerated() {
            for (neighbor, input) in [angle.nextDown, angle, angle.nextUp].enumerated() {
                r.record("neighbor_\(centerIndex)_\(side)_\(neighbor)",
                         bits(CATransform3DMakeRotation(input, 0, 0, 1)))
                r.record("mixedNeighbor_\(centerIndex)_\(side)_\(neighbor)",
                         bits(CATransform3DMakeRotation(input, 1, 1, 0)))
            }
        }
    }
}
