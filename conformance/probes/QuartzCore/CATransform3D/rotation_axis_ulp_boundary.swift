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

func probe_QuartzCore_CATransform3D_rotation_axis_ulp_boundary(_ r: Recorder) {
    let edge = CGFloat.ulpOfOne.squareRoot()
    let mixedEdge = edge / CGFloat(2).squareRoot()
    let lengths: [CGFloat] = [1e-9, 1e-8, 1e-7, 1e-6, 1e-4, 1e-3, 1e-2, 0.1,
                              edge.nextDown, edge, edge.nextUp,
                              mixedEdge.nextDown, mixedEdge, mixedEdge.nextUp]
    for (index, length) in lengths.enumerated() {
        r.record("coordinate_\(index)", bits(CATransform3DMakeRotation(1, length, 0, 0)))
        r.record("mixed_\(index)", bits(CATransform3DMakeRotation(1, length, length, 0)))
        r.record("scaledMixed_\(index)", bits(CATransform3DMakeRotation(1, length * 0.6, length * 0.8, 0)))
    }
}
