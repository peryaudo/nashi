// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_point(_ r: Recorder) {
    let v = CGPoint(x: -7, y: 3).applying(CGAffineTransform.identity)
    r.record("point", [Double(v.x), Double(v.y)])
}
