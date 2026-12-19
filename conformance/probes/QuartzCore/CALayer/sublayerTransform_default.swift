// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayerTransform_default(_ r: Recorder) {
    let layer = CALayer()
    r.record("default", [Double(layer.sublayerTransform.m11), Double(layer.sublayerTransform.m12), Double(layer.sublayerTransform.m13), Double(layer.sublayerTransform.m14), Double(layer.sublayerTransform.m21), Double(layer.sublayerTransform.m22), Double(layer.sublayerTransform.m23), Double(layer.sublayerTransform.m24), Double(layer.sublayerTransform.m31), Double(layer.sublayerTransform.m32), Double(layer.sublayerTransform.m33), Double(layer.sublayerTransform.m34), Double(layer.sublayerTransform.m41), Double(layer.sublayerTransform.m42), Double(layer.sublayerTransform.m43), Double(layer.sublayerTransform.m44)])
}
