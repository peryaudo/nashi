// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

func probe_QuartzCore_CATransform3D_invert_singular_rows(_ r: Recorder) {
    let inputs = [CATransform3D(), CATransform3D(m11: 1, m12: 2, m13: 3, m14: 4, m21: 2, m22: 4, m23: 6, m24: 8, m31: 0, m32: 1, m33: 0, m34: 0, m41: 0, m42: 0, m43: 0, m44: 1), CATransform3D(m11: 1, m12: 2, m13: 3, m14: 0, m21: 4, m22: 5, m23: 6, m24: 0, m31: 7, m32: 8, m33: 9, m34: 0, m41: 0, m42: 0, m43: 0, m44: 1), CATransform3D(m11: 0.1, m12: 0.2, m13: 0.3, m14: 0, m21: 0.4, m22: 0.5, m23: 0.6, m24: 0, m31: 0.7, m32: 0.8, m33: 0.9, m34: 0, m41: 0, m42: 0, m43: 0, m44: 1)]
    for (index, input) in inputs.enumerated() {
        let t = CATransform3DInvert(input)
        r.record("matrix_\(index)", values(t))
        r.record("bits_\(index)", bits(t))
    }
}
