// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_rotation_normalization_cutoff(_ r: Recorder) {
    // A coordinate axis isolates the squared-length test. A mixed axis tests the sum.
    let edge: CGFloat = 0x1p-511
    let mixedEdge: CGFloat = edge / (CGFloat(2).squareRoot())
    let lengths: [CGFloat] = [edge.nextDown, edge, edge.nextUp, edge / 2, edge * 2,
                              1e-150, 1e-100, 1e-50, 1e-20, 1e-10, 0.5,
                              CGFloat(1).nextDown, 1, CGFloat(1).nextUp]
    for (index, length) in lengths.enumerated() {
        r.record("coordinate_\(index)", bits(CATransform3DMakeRotation(1, length, 0, 0)))
        r.record("mixed_\(index)", bits(CATransform3DMakeRotation(1, length, length, 0)))
    }
    for (index, length) in [mixedEdge.nextDown, mixedEdge, mixedEdge.nextUp].enumerated() {
        r.record("mixedEdge_\(index)", bits(CATransform3DMakeRotation(1, length, length, 0)))
    }
    let overflowEdge: CGFloat = 0x1p512
    let mixedOverflowEdge = overflowEdge / CGFloat(2).squareRoot()
    for (index, length) in [overflowEdge.nextDown, overflowEdge, overflowEdge.nextUp].enumerated() {
        r.record("overflow_\(index)", bits(CATransform3DMakeRotation(1, length, 0, 0)))
    }
    for (index, length) in [mixedOverflowEdge.nextDown, mixedOverflowEdge, mixedOverflowEdge.nextUp].enumerated() {
        r.record("mixedOverflow_\(index)", bits(CATransform3DMakeRotation(1, length, length, 0)))
    }
}
