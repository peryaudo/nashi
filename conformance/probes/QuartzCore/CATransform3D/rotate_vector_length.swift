// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_rotate_vector_length(_ r: Recorder) {
    let inputs: [(CGFloat, CGFloat, CGFloat)] = [(0, 0, 0), (-0.0, 0, 0), (1e-200, 0, 0), (1e200, 0, 0), (1e-160, 0, 0)]
    let source = CATransform3D(m11: 21, m12: 2, m13: 3, m14: 4, m21: 5, m22: 26, m23: 7, m24: 8, m31: 9, m32: 10, m33: 31, m34: 12, m41: 13, m42: 14, m43: 15, m44: 36)
    for (index, input) in inputs.enumerated() {
        let t = CATransform3DRotate(source, 1, input.0, input.1, input.2)
        r.record("matrix_\(index)", values(t))
        r.record("bits_\(index)", bits(t))
    }
}
