// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_point_application_2(_ r: Recorder) {
    let v = CGPoint(x: -3, y: -7).applying(CGAffineTransform(rotationAngle: .pi/4))
    r.record("point", [Double(v.x), Double(v.y)])
}
