// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_setAffineTransform_matrix(_ r: Recorder) {
    let layer = CALayer()
    layer.setAffineTransform(CGAffineTransform(a: 2, b: 3, c: 4, d: 5, tx: 6, ty: 7))
    let matrix9Transform = layer.transform
    let matrix9: [Double] = [
        Double(matrix9Transform.m11), Double(matrix9Transform.m12), Double(matrix9Transform.m13), Double(matrix9Transform.m14),
        Double(matrix9Transform.m21), Double(matrix9Transform.m22), Double(matrix9Transform.m23), Double(matrix9Transform.m24),
        Double(matrix9Transform.m31), Double(matrix9Transform.m32), Double(matrix9Transform.m33), Double(matrix9Transform.m34),
        Double(matrix9Transform.m41), Double(matrix9Transform.m42), Double(matrix9Transform.m43), Double(matrix9Transform.m44)
    ]
    r.record("matrix", matrix9)
    let a = layer.affineTransform()
    r.record("affine", [a.a, a.b, a.c, a.d, a.tx, a.ty].map { Double($0) })
}
