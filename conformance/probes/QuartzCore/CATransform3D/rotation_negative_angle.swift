// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_rotation_negative_angle(_ r: Recorder) {
    let inputs: [(CGFloat, CGFloat, CGFloat)] = [(1, 0, 0), (0, 1, 0), (0, 0, 1), (-1, 0, 0), (0, -1, 0), (0, 0, -1)]
    for (index, input) in inputs.enumerated() {
        let t = CATransform3DMakeRotation(-.pi / 6, input.0, input.1, input.2)
        r.record("matrix_\(index)", values(t))
    }
}
