// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func values(_ t: CATransform3D) -> [Double] {
    [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map { Double($0) }
}

private func bits(_ t: CATransform3D) -> [String] {
    values(t).map { $0.isNaN ? "nan" : String($0.bitPattern, radix: 16) }
}

private func affineValues(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_invert_affine_path(_ r: Recorder) {
    let a = CGAffineTransform(a: 2, b: 3, c: 5, d: 7, tx: 11, ty: 13)
    var t = CATransform3DMakeAffineTransform(a)
    r.record("affine", bits(CATransform3DInvert(t)))
    r.record("coreGraphics", affineValues(a.inverted()).map { String($0.bitPattern, radix: 16) })
    t.m34 = 1e-300
    r.record("nonAffine", bits(CATransform3DInvert(t)))
}
