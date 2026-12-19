// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_point_application_0(_ r: Recorder) {
    let v = CGPoint(x: 2, y: -3).applying(CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11))
    r.record("point", [Double(v.x), Double(v.y)])
}
