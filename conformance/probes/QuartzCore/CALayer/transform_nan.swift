// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_transform_nan(_ r: Recorder) {
    let layer = CALayer()
    var t = CATransform3DIdentity
    t.m11 = .nan
    layer.transform = t
    r.record("stored", Double(layer.transform.m11))
}
