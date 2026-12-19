// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayerTransform_default(_ r: Recorder) {
    let layer = CALayer()
    let matrix8Transform = layer.sublayerTransform
    let matrix8: [Double] = [
        Double(matrix8Transform.m11), Double(matrix8Transform.m12), Double(matrix8Transform.m13), Double(matrix8Transform.m14),
        Double(matrix8Transform.m21), Double(matrix8Transform.m22), Double(matrix8Transform.m23), Double(matrix8Transform.m24),
        Double(matrix8Transform.m31), Double(matrix8Transform.m32), Double(matrix8Transform.m33), Double(matrix8Transform.m34),
        Double(matrix8Transform.m41), Double(matrix8Transform.m42), Double(matrix8Transform.m43), Double(matrix8Transform.m44)
    ]
    r.record("default", matrix8)
}
