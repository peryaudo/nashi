// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_walnut_ridge_haze(_ r: Recorder) {
    let v = CGPoint(x: -5, y: 9).applying(CGAffineTransform(rotationAngle: .pi/4))
    r.record("point", [Double(v.x), Double(v.y)])
}
