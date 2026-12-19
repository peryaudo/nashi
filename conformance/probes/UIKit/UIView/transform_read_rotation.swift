// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_transform_read_rotation(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.layer.transform = CATransform3DMakeRotation(.pi/3, 0, 1, 0)

    let t = v.transform
    r.record("affine", [t.a,t.b,t.c,t.d,t.tx,t.ty].map { Double($0) })
}
