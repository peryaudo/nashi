// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_transform_default(_ r: Recorder) {
    let layer = CALayer()
    r.record("default", [Double(layer.transform.m11), Double(layer.transform.m12), Double(layer.transform.m13), Double(layer.transform.m14), Double(layer.transform.m21), Double(layer.transform.m22), Double(layer.transform.m23), Double(layer.transform.m24), Double(layer.transform.m31), Double(layer.transform.m32), Double(layer.transform.m33), Double(layer.transform.m34), Double(layer.transform.m41), Double(layer.transform.m42), Double(layer.transform.m43), Double(layer.transform.m44)])
}
