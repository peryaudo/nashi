// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

private func affineValues(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_QuartzCore_CATransform3D_get_affine_nonaffine_fields(_ r: Recorder) {
    let fields: [WritableKeyPath<CATransform3D, CGFloat>] = [\.m13, \.m14, \.m23, \.m24, \.m31, \.m32, \.m34, \.m43, \.m33, \.m44]
    let source = CATransform3DMakeAffineTransform(CGAffineTransform(a: 2, b: 3, c: 5, d: 7, tx: 11, ty: 13))
    for (index, field) in fields.enumerated() {
        var t = source
        t[keyPath: field] = 2
        r.record("components_\(index)", affineValues(CATransform3DGetAffineTransform(t)))
    }
}
