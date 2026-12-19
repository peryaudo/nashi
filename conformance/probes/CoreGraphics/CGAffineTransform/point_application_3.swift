// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_point_application_3(_ r: Recorder) {
    let v = CGPoint(x: 1e308, y: 1).applying(CGAffineTransform(scaleX: 10, y: 10))
    r.record("point", [Double(v.x), Double(v.y)])
}
