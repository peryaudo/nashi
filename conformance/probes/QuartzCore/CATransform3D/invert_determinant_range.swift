// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_invert_determinant_range(_ r: Recorder) {
    let inputs: [(CGFloat, CGFloat, CGFloat)] = [(0, 2, 3), (1e-200, 1e-200, 1e-200), (1e-110, 1e-110, 1e-110), (1e-105, 1e-105, 1e-105), (1e200, 1e200, 1e200), (1e110, 1e110, 1e110), (1e-5, 1e-5, 1e-5), (1e-20, 1e-20, 1)]
    for (index, input) in inputs.enumerated() {
        let t = CATransform3DInvert(CATransform3DMakeScale(input.0, input.1, input.2))
        r.record("matrix_\(index)", values(t))
        r.record("bits_\(index)", bits(t))
    }
}
