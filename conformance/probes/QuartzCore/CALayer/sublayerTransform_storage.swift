// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayerTransform_storage(_ r: Recorder) {
    let layer = CALayer()
    layer.sublayerTransform = CATransform3DMakeTranslation(12, 24, 36)
    let matrix9Transform = layer.sublayerTransform
    let matrix9: [Double] = [
        Double(matrix9Transform.m11), Double(matrix9Transform.m12), Double(matrix9Transform.m13), Double(matrix9Transform.m14),
        Double(matrix9Transform.m21), Double(matrix9Transform.m22), Double(matrix9Transform.m23), Double(matrix9Transform.m24),
        Double(matrix9Transform.m31), Double(matrix9Transform.m32), Double(matrix9Transform.m33), Double(matrix9Transform.m34),
        Double(matrix9Transform.m41), Double(matrix9Transform.m42), Double(matrix9Transform.m43), Double(matrix9Transform.m44)
    ]
    r.record("matrix", matrix9)
    let matrix16Transform = layer.transform
    let matrix16: [Double] = [
        Double(matrix16Transform.m11), Double(matrix16Transform.m12), Double(matrix16Transform.m13), Double(matrix16Transform.m14),
        Double(matrix16Transform.m21), Double(matrix16Transform.m22), Double(matrix16Transform.m23), Double(matrix16Transform.m24),
        Double(matrix16Transform.m31), Double(matrix16Transform.m32), Double(matrix16Transform.m33), Double(matrix16Transform.m34),
        Double(matrix16Transform.m41), Double(matrix16Transform.m42), Double(matrix16Transform.m43), Double(matrix16Transform.m44)
    ]
    r.record("own", matrix16)
}
