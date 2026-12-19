// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_rotation_cardinal_neighbors(_ r: Recorder) {
    let turns: [CGFloat] = [.pi / 2, .pi, 3 * .pi / 2, 2 * .pi]
    let axes: [(CGFloat, CGFloat, CGFloat)] = [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 2, 3)]
    for (turn, angle) in turns.enumerated() {
        for (neighbor, input) in [angle.nextDown, angle, angle.nextUp].enumerated() {
            for (axis, vector) in axes.enumerated() {
                let t = CATransform3DMakeRotation(input, vector.0, vector.1, vector.2)
                r.record("matrix_\(turn)_\(neighbor)_\(axis)", bits(t))
            }
        }
    }
}
