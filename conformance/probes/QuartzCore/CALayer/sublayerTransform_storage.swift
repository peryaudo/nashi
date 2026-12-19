// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayerTransform_storage(_ r: Recorder) {
    let layer = CALayer()
    layer.sublayerTransform = CATransform3DMakeTranslation(12, 24, 36)
    r.record("matrix", [Double(layer.sublayerTransform.m11), Double(layer.sublayerTransform.m12), Double(layer.sublayerTransform.m13), Double(layer.sublayerTransform.m14), Double(layer.sublayerTransform.m21), Double(layer.sublayerTransform.m22), Double(layer.sublayerTransform.m23), Double(layer.sublayerTransform.m24), Double(layer.sublayerTransform.m31), Double(layer.sublayerTransform.m32), Double(layer.sublayerTransform.m33), Double(layer.sublayerTransform.m34), Double(layer.sublayerTransform.m41), Double(layer.sublayerTransform.m42), Double(layer.sublayerTransform.m43), Double(layer.sublayerTransform.m44)])
    r.record("own", [Double(layer.transform.m11), Double(layer.transform.m12), Double(layer.transform.m13), Double(layer.transform.m14), Double(layer.transform.m21), Double(layer.transform.m22), Double(layer.transform.m23), Double(layer.transform.m24), Double(layer.transform.m31), Double(layer.transform.m32), Double(layer.transform.m33), Double(layer.transform.m34), Double(layer.transform.m41), Double(layer.transform.m42), Double(layer.transform.m43), Double(layer.transform.m44)])
}
