// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_rotation_small_angle_cutoff(_ r: Recorder) {
    let edge: CGFloat = 0x1p-27
    let cosineEdge: CGFloat = 0x1p-26 / (CGFloat(2).squareRoot())
    let angles: [CGFloat] = [0, 1e-12, 1e-10, 1e-9, edge.nextDown, edge, edge.nextUp,
                             cosineEdge.nextDown, cosineEdge, cosineEdge.nextUp,
                             1e-8, 0x1p-26, 1e-7, 1e-6, 1e-5, 1e-4]
    for (index, angle) in angles.enumerated() {
        for (sign, signedAngle) in [angle, -angle].enumerated() {
            r.record("coordinate_\(index)_\(sign)", bits(CATransform3DMakeRotation(signedAngle, 0, 0, 1)))
            r.record("mixed_\(index)_\(sign)", bits(CATransform3DMakeRotation(signedAngle, 1, 1, 0)))
        }
    }
}
