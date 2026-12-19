// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_affineTransform_depth(_ r: Recorder) {
    let layer = CALayer()
    var perspective = CATransform3DIdentity
    perspective.m34 = -0.01
    for (index, t) in [CATransform3DMakeRotation(.pi / 3, 0, 1, 0), CATransform3DMakeTranslation(3, 4, 50), perspective].enumerated() {
        layer.transform = t
        let a = layer.affineTransform()
        r.record("a-"+String(index), [a.a, a.b, a.c, a.d, a.tx, a.ty].map { Double($0) })
    }
}
